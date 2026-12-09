{ config, pkgs, ... }:
let
  tomlFormat = pkgs.formats.toml { };
  toTOML = tomlFormat.generate "config.toml";
  p = config.sops.placeholder;
in
{
  options.codewhale = {
    config = pkgs.lib.mkOption {
      description = ''
        Configuration written to {file}`~/.codewhale/config.toml`
      '';
      type = tomlFormat.type;
    };
  };

  config.home.file.".codewhale/config.toml" = {
    source = toTOML config.codewhale.config;
    mutable = true;
  };

  config.codewhale.config = {
    allow_shell = true;
    update.check_for_updates = true;
    default_text_model = "deepseek-v4-flash";
    reasoning_effort = "high";
    route_preferences_version = 1;
    providers.deepseek.api_key = p."password/codewhale_token";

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
  };

  config.sopsAnything.homeFiles = [ ".codewhale/config.toml" ];
}
