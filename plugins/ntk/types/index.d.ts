export type NtkPanelScope = "session" | "project" | "all";

export type NtkPanelState = "all" | "held" | "problem";

export type NtkPanelView = {
  scope: NtkPanelScope;
  state: NtkPanelState;
  page: number;
  open: string | null;
  with: string | null;
};

declare module "claude-code" {
  interface PluginState {
    ntk: { panel: NtkPanelView };
  }
}
