{
  pkgs,
  lib,
  config,
  userConfig,
  ...
}: let
  link = path: {source = config.lib.file.mkOutOfStoreSymlink "${userConfig.flakeDir}/${path}";};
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
      ".claude/CLAUDE.md" = link "dotfiles/claude/CLAUDE.md";
      # Written by `task agents:generate`, with the rules that only Claude Code loads.
      ".codex/AGENTS.md" = link "dotfiles/generated/AGENTS.md";
      ".config/opencode/AGENTS.md" = link "dotfiles/generated/AGENTS.md";
      ".gemini/AGENTS.md" = link "dotfiles/generated/AGENTS.md";

      ".claude/skills" = link "dotfiles/claude/skills";
      # Codex, opencode and Antigravity all read ~/.agents/skills.
      ".agents/skills" = link "dotfiles/generated/skills";

      # Tool-neutral path for the rules that skills and the generated AGENTS.md name.
      ".agents/rules" = link "dotfiles/claude/rules";
      ".claude/rules" = link "dotfiles/claude/rules";

      # The PreToolUse hook of both Codex and Antigravity.
      ".agents/guard.py" = link "tools/agent-sync/guard.py";
    };
  };
}
