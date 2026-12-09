{
  config,
  lib,
  pkgs,
  ...
}:
let
  tomlFormat = pkgs.formats.toml { };
  toTOML = tomlFormat.generate "config.toml";
  p = config.sops.placeholder;
in
{
  imports = [
    ../agents
  ];

  options.codewhale = {
    config = lib.mkOption {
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

  config.home.file.".codewhale/AGENTS.md" = lib.mkIf (config.agents.context != [ ]) {
    text = lib.concatStringsSep "\n" config.agents.context;
  };

  config.codewhale.config = {
    allow_shell = true;
    update.check_for_updates = true;
    default_text_model = "deepseek-v4-flash";
    reasoning_effort = "high";
    route_preferences_version = 1;
    providers.deepseek.api_key = p."password/codewhale_token";

    projects = lib.genAttrs config.agents.trustedProjects (_: {
      trust_level = "trusted";
    });
  };

  config.sopsAnything.homeFiles = [ ".codewhale/config.toml" ];
}
