{
  config,
  lib,
  pkgsUnstable,
  ...
}:
{
  imports = [
    ../agents
  ];

  programs.codex.enable = true;
  programs.codex.package = pkgsUnstable.codex;
  programs.codex.settings = {
    model = "gpt-6.1-sol";
    model_reasoning_effort = "high";

    projects = lib.genAttrs config.agents.trustedProjects (_: {
      trust_level = "trusted";
    });

    tui = {
      vim_mode_default = true;
      keymap.composer.queue = [ ];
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

  programs.codex.context = lib.concatStringsSep "\n" config.agents.context;

  home.file.".codex/config.toml".mutable = true;
}
