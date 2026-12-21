{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../common_desktop.nix

    ../modules/firefox/pinned-sites-home.nix
    ../modules/chromium.nix
    ../modules/codewhale
    ../modules/codex

    ../modules/sops

    ./ssh
  ];

  home.pointerCursor.size = 32;

  chromium.enableVaapiAmdFeatures = true;

  alacritty.font = "JetBrainsMono Nerd Font";
  alacritty.fontSize = 7.0;

  sops.secrets."password/codewhale_token" = { };

  sops.secrets."password/codex_deepseek_token" = { };
  programs.codex.settings = {
    model = lib.mkForce "deepseek-flash";
    model_provider = "deepseek";
    model_providers.deepseek = {
      name = "DeepSeek";
      base_url = "https://api.deepseek.com/v1";
      wire_api = "responses";
      experimental_bearer_token = config.sops.placeholder."password/codex_deepseek_token";
    };
  };
  sopsAnything.homeFiles = [ ".codex/config.toml" ];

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
