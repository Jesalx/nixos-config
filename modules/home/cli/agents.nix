{
  pkgs,
  lib,
  config,
  userConfig,
  ...
}: let
  agents = "${userConfig.flakeDir}/dotfiles/agents";
  link = path: {source = config.lib.file.mkOutOfStoreSymlink "${agents}/${path}";};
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
      ".claude/CLAUDE.md" = link "AGENTS.md";
      ".codex/AGENTS.md" = link "AGENTS.md";
      ".config/opencode/AGENTS.md" = link "AGENTS.md";
      ".gemini/AGENTS.md" = link "AGENTS.md";

      # Codex, opencode and Antigravity all read ~/.agents/skills.
      ".agents/skills" = link "skills";
      ".claude/skills" = link "skills";

      # Tool-neutral path for shared skills; Claude and Antigravity read their own dirs.
      ".agents/rules" = link "rules";
      ".claude/rules" = link "rules";
      ".gemini/config/rules" = link "rules";
    };
  };
}
