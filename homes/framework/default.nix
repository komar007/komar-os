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
  codewhale.config =
    let
      home = config.home.homeDirectory;
    in
    {
      projects."${home}/repos/blog".trust_level = "trusted";
      projects."${home}/repos/blog.komar.be".trust_level = "trusted";
      projects."${home}/repos/cargo-lock-fetch".trust_level = "trusted";
      projects."${home}/repos/hm-mutable-files".trust_level = "trusted";
      projects."${home}/repos/kex".trust_level = "trusted";
    };

  home.packages = with pkgs; [
    exiftool
    signal-desktop
    flashgbx
  ];

  home.stateVersion = "24.11";
}
