{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.tmux.top = {
    windows = lib.mkOption {
      type = with lib.types; listOf str;
      default = [ ];
    };
  };

  config.tmux.commonSessionNames = [
    "top"
  ];

  config.tmux.sessionShells.top =
    let
      cases = lib.imap1 (i: command: "${toString i}) ${command} ;;") config.tmux.top.windows;
    in
    pkgs.lib.getExe (
      pkgs.writeShellApplication {
        name = "top";
        text = ''
          case $(tmux display-message -pF '#{window_index}') in
          ${lib.concatStringsSep "\n" cases}
          *) "$SHELL" ;;
          esac
        '';
      }
    );
}
