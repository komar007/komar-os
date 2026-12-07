{ config, pkgsUnstable, ... }:
{
  programs.codex.enable = true;
  programs.codex.package = pkgsUnstable.codex;
  programs.codex.settings = {
    model = "gpt-6.1-sol";
    model_reasoning_effort = "high";

    projects =
      let
        home = config.home.homeDirectory;
      in
      {
        "${home}/repos/dot-nvim".trust_level = "trusted";
        "${home}/repos/komar-os".trust_level = "trusted";
        "${home}/repos/dot-tmux".trust_level = "trusted";
        "${home}/temp".trust_level = "trusted";
      };

    tui = {
      screen_reader_detection_done = true;
      mouse_scroll_speed = 5;
      status_line = [
        "model-with-reasoning"
        "current-dir"
        "run-state"
        "thread-name"
        "five-hour-limit"
        "weekly-limit"
      ];
      status_line_use_colors = true;
      copy_on_select = "always";
      terminal_title = [
        "app-name"
        "activity"
        "thread-name"
        "project-name"
      ];

      model_availability_nux = {
        "gpt-5.5" = 4;
        "gpt-5.6-sol" = 3;
        "gpt-6.1-sol" = 4;
      };
    };

    features = {
      inline_suggestions = false;
    };
  };

  programs.codex.context = ''
    # Global working rules

    - When a needed command-line tool is unavailable, use the installed comma program
      (`, <command>`) before working around its absence or installing it persistently.
    - Prefer existing project environments and installed tools when their versions matter,
      especially when diagnosing an installed program.
    - Unless instructed otherwise, always hand off the work in git workspaces by leaving file modifications
      unstaged, file additions tracked but not staged (using git add -N), git-tracked file removals by
      removing files from directory, but not staging removal.
  '';

  home.file.".codex/config.toml".mutable = true;
}
