{ config, lib, ... }:
{
  options.agents = {
    context = lib.mkOption {
      type = with lib.types; listOf lines;
      default = [ ];
      description = ''
        Global agent instructions shared by every coding agent.
        Entries are concatenated into a single Markdown document.
      '';
    };

    trustedProjects = lib.mkOption {
      type = with lib.types; listOf str;
      default = [ ];
      description = "Absolute paths trusted by every coding agent";
    };
  };

  config.agents.context = [
    ''
      # Global working rules

      - When a needed command-line tool is unavailable, use the installed comma program
        (`, <command>`) before working around its absence or installing it persistently.
      - Prefer existing project environments and installed tools when their versions matter,
        especially when diagnosing an installed program.
      - Unless instructed otherwise, always hand off the work in git workspaces by leaving file modifications
        unstaged, file additions tracked but not staged (using git add -N), git-tracked file removals by
        removing files from directory, but not staging removal.
      - Never leave notes or comments in code or documentation that document how you are changing
        code, documentation or design. These notes must always document the current state of the
        implementation. Code comments and documentation about prior versions, removed code or
        discarded approaches are only allowed if they document genuine pitfalls to be avoided in the
        future or design decisions consulted with and explicitly confirmed by the user. An exception
        to this rule applies in implementation reports, if requested by the user. Description of
        introduced changes is expected in implementation reports and prompt responses.
    ''
  ];

  config.agents.trustedProjects =
    let
      home = config.home.homeDirectory;
    in
    [
      "${home}/repos/dot-nvim"
      "${home}/repos/komar-os"
      "${home}/repos/dot-tmux"
      "${home}/temp"
    ];
}
