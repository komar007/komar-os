{
  config,
  lib,
  pkgs,
  tmuxModule,
  tmuxAlacrittyModule,
  tmuxPackage,
  ...
}:
{
  options.tmux = {
    sessionShells = lib.mkOption {
      type = with lib.types; attrsOf str;
      default = { };
    };
    commonSessionNames = lib.mkOption {
      type = with lib.types; listOf str;
      default = [ ];
    };
  };

  imports = [
    tmuxModule
    tmuxAlacrittyModule
  ];

  config.dot-tmux.program = tmuxPackage.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.makeWrapper ];
    postInstall = (old.postInstall or "") + ''
      wrapProgram $out/bin/tmux \
        --unset SHLVL
    '';
  });

  config.dot-tmux.open-url = lib.getExe (
    pkgs.writeShellApplication {
      name = "open-url";
      runtimeInputs = with pkgs; [
        pkgs.kex
        xdg-utils
      ];
      text = ''
        kex open "$@" || xdg-open "$@"
      '';
    }
  );

  # TODO: perhaps generate .session_dir.sh in a similar way as .shell.sh
  config.home.file.".session_dir.sh".source = ./session_dir.sh;

  config.home.file.".shell.sh".source =
    let
      shells = config.tmux.sessionShells;
      cases = lib.attrsets.mapAttrsToList (ses: sh: "${ses}) exec ${sh};;") shells;
      shell =
        "case \"$1\" in\n"
        + (builtins.concatStringsSep "" (builtins.map (c: "\t${c}\n") cases))
        + "\t*) exec \"$SHELL\";;\n"
        + "esac";
    in
    lib.getExe (pkgs.writeShellScriptBin "shell.sh" shell);

  config.home.file.".tmux_common_session_names" =
    let
      names = config.tmux.commonSessionNames;
    in
    {
      enable = lib.lists.length names > 0;
      text = lib.strings.concatStringsSep "\n" names + "\n";
    };

  config.tmux = {
    commonSessionNames = [
      "config"
    ];

    top.windows = [
      "btop"
    ];
  };
}
