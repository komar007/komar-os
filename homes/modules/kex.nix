{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  battery = pkgs.writeShellApplication {
    name = "battery";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      for supply in /sys/class/power_supply/BAT*; do
        if [ -r "$supply/capacity" ]; then
          cat "$supply/capacity" "$supply/status"
          exit 0
        fi
      done
      echo "battery: no battery found" >&2
      exit 1
    '';
  };

  kexEnv = {
    KEX_TOOL_battery = lib.getExe battery;
    KEX_TOOL_SAFE_battery = "1";
  };

  kexOverlay = final: prev: {
    kex = prev.symlinkJoin {
      name = "kex";
      paths = [ prev.kex ];
      nativeBuildInputs = [ prev.makeWrapper ];
      meta = prev.kex.meta // {
        mainProgram = "kex";
      };
      postBuild = ''
        wrapProgram $out/bin/kex \
          ${lib.concatStringsSep " " (
            lib.mapAttrsToList (
              name: value: "--set-default ${lib.escapeShellArg name} ${lib.escapeShellArg value}"
            ) kexEnv
          )}
      '';
    };
  };
in
{
  nixpkgs.overlays = [
    inputs.kex.overlays.default
    kexOverlay
  ];

  home.packages = [ pkgs.kex ];
}
