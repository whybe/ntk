#!/bin/sh
# Checks for this repository's tree and Release files.
# Called by .github/workflows/ci.yml and .github/workflows/release.yml.
#
#   sh scripts/check.sh hangul [DIR]       no Hangul character in any file or file name under DIR
#                                          (default .; .git is skipped; the contents of plugins/*/icon.png
#                                          are not read)
#   sh scripts/check.sh links [DIR]        no link to the private development repository: its owner/name in any
#                                          file or file name, or a bare #<number> issue reference in a Markdown
#                                          file at the top of DIR (default .; .git is skipped)
#   sh scripts/check.sh notes VERSION [FILE]
#                                          print the section '## VERSION ...' of FILE (default CHANGELOG.md):
#                                          the lines up to the next '## ' line, without leading and trailing
#                                          blank lines; fails if there is no such section or it is empty
#   sh scripts/check.sh tree [DIR]         plugin versions agree, plugins/ntk/SHA256SUMS is well formed,
#                                          and every line of it is embedded in the hook bundle and the shim
#   sh scripts/check.sh tag [--at-head]    tag v<version> exists (with --at-head: and is HEAD)
#   sh scripts/check.sh assets DIR [SUMS]  DIR holds exactly the Release files and they match SUMS
#                                          (default plugins/ntk/SHA256SUMS)
#   sh scripts/check.sh release [VERSION]  download the files of Release v<VERSION> (default: the plugin
#                                          version) and run `assets` on them
#   sh scripts/check.sh validate [DIR]     `claude plugin validate --strict` on DIR (default .) with no error or
#                                          warning, except the bin/ warning (claude.ai refuses bin/ files;
#                                          Claude Code loads them, and plugins/ntk/bin/ntk is how ntk is found)
#   sh scripts/check.sh recipe [--list] FILE
#                                          run, in order, each ```bash block of the Markdown FILE whose fence
#                                          opens on the line right after a line that is exactly <!-- ci:run -->;
#                                          stops at the first block that fails (--list: only print the blocks)
#
# POSIX sh. Needs grep, find, jq, gzip, cmp, and sha256sum or shasum; `release` also needs curl or wget,
# `validate` needs claude, `recipe` and `notes` need awk.
# Exit code 0 = all checks passed, 1 = a check failed, 2 = usage error.
set -eu

PLATFORMS="darwin-arm64 linux-x64 linux-arm64"
failed=0
tmpdirs=""
trap 'rm -rf $tmpdirs' EXIT

# A new temporary directory, removed when the script exits.
tmpdir() {
	td=$(mktemp -d) || die "mktemp failed"
	tmpdirs="$tmpdirs $td"
}

err() {
	echo "check.sh: $*" >&2
	failed=1
}

die() {
	echo "check.sh: $*" >&2
	exit 1
}

usage() {
	sed -n '2,32p' "$0" | sed 's/^# \{0,1\}//' >&2
	exit 2
}

finish() {
	if [ "$failed" -ne 0 ]; then
		exit 1
	fi
	echo "check.sh: $1 ok"
}

# Hangul ranges, matched as UTF-8 bytes with LC_ALL=C. Written as octal escapes only, so this
# script never contains the characters it looks for:
#   U+AC00-D7A3 syllables and U+D7B0-D7FF jamo extended-B   EA B0-BF | EB | EC | ED 80-9F
#   U+A960-A97F jamo extended-A                             EA A5 A0-BF
#   U+1100-11FF jamo                                        E1 84-87
#   U+3130-318F compatibility jamo                          E3 84 B0-BF | E3 85 | E3 86 80-8F
#   U+FFA0-FFDC halfwidth jamo                              EF BE A0-BF | EF BF 80-9C
#   U+3200-321E parenthesized Hangul                        E3 88 80-9E
#   U+3260-327E circled Hangul                              E3 89 A0-BE
hangul_re() {
	printf '\352[\260-\277]|\352\245[\240-\277]|[\353\354]|\355[\200-\237]|\341[\204-\207]|\343\204[\260-\277]|\343\205|\343\206[\200-\217]|\357\276[\240-\277]|\357\277[\200-\234]|\343\210[\200-\236]|\343\211[\240-\276]'
}

sha256() {
	if command -v sha256sum >/dev/null 2>&1; then
		sha256sum "$1" | cut -d ' ' -f 1
	elif command -v shasum >/dev/null 2>&1; then
		shasum -a 256 "$1" | cut -d ' ' -f 1
	else
		die "neither sha256sum nor shasum is installed"
	fi
}

need() {
	for tool in "$@"; do
		command -v "$tool" >/dev/null 2>&1 || die "$tool is not installed"
	done
}

# Plugin version, checked to be the same in both plugins. Exits on any problem, so callers can use $(...).
plugin_version() {
	pv_dir=$1
	pv_ntk=$(jq -r '.version // empty' "$pv_dir/plugins/ntk/.claude-plugin/plugin.json") ||
		die "cannot read plugins/ntk/.claude-plugin/plugin.json"
	pv_state=$(jq -r '.version // empty' "$pv_dir/plugins/ntk-state/.claude-plugin/plugin.json") ||
		die "cannot read plugins/ntk-state/.claude-plugin/plugin.json"
	if ! printf '%s\n' "$pv_ntk" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'; then
		die "plugins/ntk version is not MAJOR.MINOR.PATCH: '$pv_ntk'"
	fi
	if [ "$pv_state" != "$pv_ntk" ]; then
		die "plugins/ntk-state version '$pv_state' differs from plugins/ntk version '$pv_ntk'"
	fi
	printf '%s\n' "$pv_ntk"
}

# SUMS must hold exactly one line per platform for the .gz file and one for the unpacked file,
# in sha256sum text form: 64 lowercase hex digits, two spaces, file name.
check_sums_form() {
	cs_file=$1
	[ -s "$cs_file" ] || die "$cs_file is missing or empty"
	# read skips a last line without a newline, so the loops over this file would miss it.
	[ -z "$(tail -c 1 "$cs_file")" ] || die "$cs_file must end with a newline"
	cs_bad=$(grep -Ev '^[0-9a-f]{64}  ntk-(darwin-arm64|linux-x64|linux-arm64)(\.gz)?$' "$cs_file" || true)
	if [ -n "$cs_bad" ]; then
		err "$cs_file has lines that are not '<sha256>  ntk-<platform>[.gz]':"
		printf '%s\n' "$cs_bad" | head -n 10 >&2
	fi
	for cs_p in $PLATFORMS; do
		for cs_name in "ntk-$cs_p.gz" "ntk-$cs_p"; do
			cs_n=$(grep -Ec "^[0-9a-f]{64}  $cs_name\$" "$cs_file" || true)
			if [ "$cs_n" != 1 ]; then
				err "$cs_file must list $cs_name exactly once (found $cs_n)"
			fi
		done
	done
}

cmd_hangul() {
	h_dir=${1:-.}
	[ -d "$h_dir" ] || die "not a directory: $h_dir"
	h_re=$(hangul_re)
	h_names=$(find "$h_dir" -name .git -prune -o -print | LC_ALL=C grep -E -e "$h_re" || true)
	if [ -n "$h_names" ]; then
		err "Hangul in file names:"
		printf '%s\n' "$h_names" | head -n 50 >&2
	fi
	# /dev/null makes grep print the file name even when find passes a single file.
	# -a reads files with NUL bytes as text, so GNU grep prints their matching lines too.
	# The plugin icons are PNG images: their compressed bytes can look like Hangul, so their contents are
	# skipped. Any other file, a PNG elsewhere included, is read.
	h_hits=$(find "$h_dir" -name .git -prune -o -type f ! -path '*/plugins/*/icon.png' -exec env LC_ALL=C grep -a -n -E -e "$h_re" /dev/null {} + |
		LC_ALL=C cut -d : -f 1,2 || true)
	if [ -n "$h_hits" ]; then
		err "Hangul in file contents (file:line):"
		printf '%s\n' "$h_hits" | head -n 50 >&2
	fi
	finish hangul
}

# The private development repository, written in two pieces so this script never contains it.
private_repo() {
	printf '%s/%s' whybe "need-to-know"
}

cmd_links() {
	l_dir=${1:-.}
	[ -d "$l_dir" ] || die "not a directory: $l_dir"
	l_repo=$(private_repo)
	# Names relative to DIR: the path to DIR itself is not part of the tree.
	l_names=$(cd "$l_dir" && find . -name .git -prune -o -print | grep -i -F -e "$l_repo" || true)
	if [ -n "$l_names" ]; then
		err "the private repository in file names:"
		printf '%s\n' "$l_names" | head -n 50 >&2
	fi
	l_hits=$(find "$l_dir" -name .git -prune -o -type f -exec grep -a -n -i -F -e "$l_repo" /dev/null {} + |
		cut -d : -f 1,2 || true)
	if [ -n "$l_hits" ]; then
		err "the private repository in file contents (file:line):"
		printf '%s\n' "$l_hits" | head -n 50 >&2
	fi
	# A bare #<number> not after & (an HTML character reference) and not followed by a word character or '-'
	# (a heading link such as #2-install).
	l_refs=$(find "$l_dir" -maxdepth 1 -type f -name '*.md' -exec grep -a -n -E \
		-e '(^|[^&])#[0-9]+([^0-9A-Za-z_-]|$)' /dev/null {} + | cut -d : -f 1,2 || true)
	if [ -n "$l_refs" ]; then
		err "bare #<number> references in top-level Markdown files (file:line):"
		printf '%s\n' "$l_refs" | head -n 50 >&2
	fi
	finish links
}

cmd_notes() {
	[ $# -ge 1 ] && [ $# -le 2 ] || usage
	n_ver=$1
	n_file=${2:-CHANGELOG.md}
	need awk
	[ -f "$n_file" ] || die "not a file: $n_file"
	# Same rule as changelogSection in the source repository: the heading is '## VERSION' or starts
	# with '## VERSION '; the body ends before the next line that starts with '## '.
	awk -v head="## $n_ver" '
		found == 0 && ($0 == head || index($0, head " ") == 1) { found = 1; next }
		found == 1 && substr($0, 1, 3) == "## " { exit }
		found == 1 { line[++n] = $0 }
		END {
			first = 1
			while (first <= n && line[first] ~ /^[ \t\r]*$/) first++
			last = n
			while (last >= first && line[last] ~ /^[ \t\r]*$/) last--
			if (first > last) exit 1
			for (i = first; i <= last; i++) print line[i]
		}' "$n_file" || die "no section for $n_ver in $n_file"
}

cmd_tree() {
	t_dir=${1:-.}
	need jq
	t_ver=$(plugin_version "$t_dir")
	t_market="$t_dir/.claude-plugin/marketplace.json"
	if ! jq -e '.name == "need-to-know"' "$t_market" >/dev/null; then
		err "marketplace name is not need-to-know"
	fi
	if ! jq -e '[.plugins[]?.name] | (index("ntk") != null) and (index("ntk-state") != null)' "$t_market" >/dev/null; then
		err "marketplace does not list both ntk and ntk-state"
	fi
	for t_v in $(jq -r '[.metadata.version?, (.plugins[]? | .version?)] | map(select(. != null)) | .[]' "$t_market"); do
		if [ "$t_v" != "$t_ver" ]; then
			err "marketplace has version '$t_v', plugins have '$t_ver'"
		fi
	done
	t_sums="$t_dir/plugins/ntk/SHA256SUMS"
	check_sums_form "$t_sums"
	for t_f in plugins/ntk/hooks/register.js plugins/ntk/bin/ntk; do
		if [ ! -f "$t_dir/$t_f" ]; then
			err "$t_f is missing"
			continue
		fi
		while IFS= read -r t_line; do
			grep -qF -e "$t_line" "$t_dir/$t_f" || err "$t_f does not embed SHA256SUMS line: $t_line"
		done <"$t_sums"
		grep -qF -e "$t_ver" "$t_dir/$t_f" || err "$t_f does not embed version $t_ver"
	done
	finish "tree (version $t_ver)"
}

cmd_tag() {
	need git jq
	g_ver=$(plugin_version .)
	g_tag=$(git rev-parse -q --verify "refs/tags/v$g_ver^{commit}" || true)
	[ -n "$g_tag" ] || die "tag v$g_ver not found (fetch it first)"
	if [ "${1:-}" = --at-head ]; then
		g_head=$(git rev-parse HEAD)
		[ "$g_head" = "$g_tag" ] || err "HEAD $g_head is not tag v$g_ver ($g_tag)"
	fi
	finish "tag v$g_ver"
}

cmd_assets() {
	[ $# -ge 1 ] || usage
	a_dir=$1
	a_sums=${2:-plugins/ntk/SHA256SUMS}
	need gzip cmp
	[ -d "$a_dir" ] || die "not a directory: $a_dir"
	check_sums_form "$a_sums"
	[ "$failed" -eq 0 ] || exit 1

	a_want=$({
		echo SHA256SUMS
		for a_p in $PLATFORMS; do echo "ntk-$a_p.gz"; done
	} | LC_ALL=C sort)
	a_have=$(find "$a_dir/." ! -name . -prune -print | sed 's|.*/||' | LC_ALL=C sort)
	if [ "$a_have" != "$a_want" ]; then
		err "$a_dir must hold exactly these files:"
		printf '  %s\n' "$a_want" >&2
		echo "has:" >&2
		printf '  %s\n' "$a_have" >&2
	fi
	if [ -f "$a_dir/SHA256SUMS" ] && ! cmp -s "$a_dir/SHA256SUMS" "$a_sums"; then
		err "$a_dir/SHA256SUMS differs from $a_sums"
	fi

	tmpdir
	a_tmp=$td
	while read -r a_hash a_name; do
		case $a_name in
		*.gz) a_file="$a_dir/$a_name" ;;
		*)
			a_file="$a_tmp/$a_name"
			if [ -f "$a_dir/$a_name.gz" ]; then
				gzip -dc "$a_dir/$a_name.gz" >"$a_file" || err "cannot unpack $a_name.gz"
			fi
			;;
		esac
		if [ ! -f "$a_file" ]; then
			err "missing $a_name"
		elif [ "$(sha256 "$a_file")" != "$a_hash" ]; then
			err "checksum mismatch: $a_name"
		fi
	done <"$a_sums"
	finish "assets in $a_dir"
}

fetch() {
	if command -v curl >/dev/null 2>&1; then
		if [ -n "${CHECK_RELEASE_BASE:-}" ]; then
			curl -fsSL --retry 2 --max-time 600 -o "$2" "$1"
		else
			curl -fsSL --proto '=https' --tlsv1.2 --retry 2 --max-time 600 -o "$2" "$1"
		fi
	elif command -v wget >/dev/null 2>&1; then
		wget -q -T 600 -O "$2" "$1"
	else
		die "neither curl nor wget is installed"
	fi
}

cmd_release() {
	need jq
	r_ver=${1:-$(plugin_version .)}
	# CHECK_RELEASE_BASE is for testing this script only (for example a file:// URL).
	r_base=${CHECK_RELEASE_BASE:-https://github.com/${GITHUB_REPOSITORY:-whybe/ntk}/releases/download}
	tmpdir
	r_dir=$td
	for r_name in SHA256SUMS $(for r_p in $PLATFORMS; do printf 'ntk-%s.gz ' "$r_p"; done); do
		fetch "$r_base/v$r_ver/$r_name" "$r_dir/$r_name" || die "cannot download $r_name of v$r_ver"
	done
	cmd_assets "$r_dir" plugins/ntk/SHA256SUMS
}

# The one warning allowed by `validate`: Claude Code loads bin/, only the claude.ai catalog refuses it.
BIN_WARNING="claude.ai refuses a plugin with files in its bin/ folder"

cmd_validate() {
	need claude jq
	v_dir=${1:-.}
	[ -d "$v_dir" ] || die "not a directory: $v_dir"
	tmpdir
	v_out="$td/report.json"
	# The exit code is 1 for any warning with --strict; the JSON report decides instead.
	claude plugin validate --strict --json "$v_dir" >"$v_out" 2>"$td/err" || true
	if ! jq -e '.manifest | type == "object"' "$v_out" >/dev/null 2>&1; then
		cat "$td/err" >&2
		die "claude plugin validate gave no report for $v_dir"
	fi
	v_bad=$(jq -r --arg bin "$BIN_WARNING" '
		[.manifest, (.contents // [])[]] | map(select(type == "object"))[]
		| ((.errors // [])[] | "error: \(.path // "-"): \(.message)"),
		  ((.warnings // [])[]
		    | select((.path == "bin" and (.message | startswith($bin))) | not)
		    | "warning: \(.path // "-"): \(.message)")' "$v_out")
	# A failed report must be explained by the allowed warning; anything else counts as a failure.
	if [ -z "$v_bad" ] && ! jq -e --arg bin "$BIN_WARNING" '
		.success == true
		or ([.manifest, (.contents // [])[]] | map(select(type == "object") | (.warnings // [])[]
		    | select(.path == "bin" and (.message | startswith($bin)))) | length > 0)' "$v_out" >/dev/null; then
		v_bad="error: -: success is false with no listed problem"
	fi
	# Without --strict only errors fail, so the allowed bin/ warning cannot hide a real error there.
	claude plugin validate --json "$v_dir" >"$td/plain.json" 2>/dev/null || true
	if [ -z "$v_bad" ] && ! jq -e '.success == true' "$td/plain.json" >/dev/null 2>&1; then
		v_bad="error: -: validate without --strict did not succeed"
	fi
	if [ -n "$v_bad" ]; then
		err "claude plugin validate --strict $v_dir:"
		printf '%s\n' "$v_bad" >&2
	fi
	finish "validate $v_dir"
}

# The recipe mark. Only this HTML comment is allowed in the Markdown files of this repository.
CI_RUN_MARK="<!-- ci:run -->"

cmd_recipe() {
	need awk
	r_list=0
	if [ "${1:-}" = --list ]; then
		r_list=1
		shift
	fi
	[ $# -eq 1 ] || usage
	r_file=$1
	[ -f "$r_file" ] || die "not a file: $r_file"
	tmpdir
	# One file per marked block: $td/1, $td/2, ... A mark that is not alone on its line, is not followed
	# by a ```bash fence, or whose block never closes is an error.
	r_n=$(awk -v mark="$CI_RUN_MARK" -v dir="$td" '
		{ line[NR] = $0 }
		END {
			n = 0
			bad = 0
			for (i = 1; i <= NR; i++) {
				if (index(line[i], mark) == 0) continue
				if (line[i] != mark || line[i + 1] != "```bash") {
					print "check.sh: misplaced " mark " at line " i > "/dev/stderr"
					bad = 1
					continue
				}
				j = i + 2
				while (j <= NR && substr(line[j], 1, 3) != "```") j++
				if (j > NR) {
					print "check.sh: block after the mark at line " i " is not closed" > "/dev/stderr"
					bad = 1
					continue
				}
				n++
				f = dir "/" n
				printf "" > f
				for (k = i + 2; k < j; k++) print line[k] > f
				close(f)
			}
			print n
			exit bad
		}' "$r_file") || die "bad recipe marks in $r_file"
	[ "$r_n" -gt 0 ] || die "no block marked $CI_RUN_MARK in $r_file"
	r_sh="sh"
	if command -v bash >/dev/null 2>&1; then
		r_sh=bash
	fi
	r_i=1
	while [ "$r_i" -le "$r_n" ]; do
		if [ "$r_list" -eq 1 ]; then
			cat "$td/$r_i"
		else
			sed 's/^/+ /' "$td/$r_i"
			"$r_sh" -e "$td/$r_i" || die "recipe block $r_i of $r_file failed"
		fi
		r_i=$((r_i + 1))
	done
	if [ "$r_list" -eq 0 ]; then
		finish "recipe $r_file ($r_n blocks)"
	fi
}

[ $# -ge 1 ] || usage
cmd=$1
shift
case $cmd in
hangul) cmd_hangul "$@" ;;
links) cmd_links "$@" ;;
notes) cmd_notes "$@" ;;
tree) cmd_tree "$@" ;;
tag) cmd_tag "$@" ;;
assets) cmd_assets "$@" ;;
release) cmd_release "$@" ;;
validate) cmd_validate "$@" ;;
recipe) cmd_recipe "$@" ;;
*) usage ;;
esac
