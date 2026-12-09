{ config, pkgs, ... }:
{
  imports = [
    ../common_desktop.nix

    ../modules/firefox/pinned-sites-home.nix
    ../modules/chromium.nix
    ../modules/codewhale

    ../modules/sops

    ./ssh
  ];

  home.pointerCursor.size = 32;

  chromium.enableVaapiAmdFeatures = true;

  alacritty.font = "JetBrainsMono Nerd Font";
  alacritty.fontSize = 7.0;

  sops.secrets."password/codewhale_token" = { };
  agents.trustedProjects =
    let
      home = config.home.homeDirectory;
    in
    [
      "${home}/repos/blog"
      "${home}/repos/blog.komar.be"
      "${home}/repos/cargo-lock-fetch"
      "${home}/repos/hm-mutable-files"
      "${home}/repos/kex"
    ];

  home.packages = with pkgs; [
    exiftool
    signal-desktop
    flashgbx
  ];

  home.stateVersion = "24.11";
}
