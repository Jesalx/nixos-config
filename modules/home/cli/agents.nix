{
  pkgs,
  lib,
  config,
  userConfig,
  ...
}: let
  dotfiles = "${userConfig.flakeDir}/dotfiles";
  link = path: {source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";};
in {
  options = {
    agents.enable = lib.mkEnableOption "enables instructions, rules and skills shared by coding agents";
  };
  config = lib.mkIf config.agents.enable {
    # The commit and pr skills scan for secrets with it.
    home.packages = with pkgs; [
      betterleaks
    ];

    home.file = {
      ".claude/CLAUDE.md" = link "claude/CLAUDE.md";
      # Written by `task agents:generate`, with the rules that only Claude Code loads.
      ".codex/AGENTS.md" = link "generated/AGENTS.md";
      ".config/opencode/AGENTS.md" = link "generated/AGENTS.md";
      ".gemini/AGENTS.md" = link "generated/AGENTS.md";

      # Codex, opencode and Antigravity all read ~/.agents/skills.
      ".agents/skills" = link "claude/skills";
      ".claude/skills" = link "claude/skills";

      # Tool-neutral path for the rules that skills and the generated AGENTS.md name.
      ".agents/rules" = link "claude/rules";
      ".claude/rules" = link "claude/rules";

      # The PreToolUse hook of both Codex and Antigravity.
      ".agents/guard.py" = link "agent-sync/guard.py";
    };
  };
}
