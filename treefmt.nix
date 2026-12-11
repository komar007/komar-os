{ ... }:
{
  projectRootFile = "flake.nix";

  programs.nixfmt.enable = true;
  settings.formatter.nixfmt.excludes = [ "machines/*/hardware-configuration.nix" ];

  programs.mdformat.enable = true;
  programs.mdformat = {
    plugins =
      pkgs: with pkgs; [
        mdformat-gfm
        mdformat-gfm-alerts
        mdformat-footnote
        mdformat-front-matters
      ];
    settings = {
      wrap = 100;
    };
  };

  programs.shfmt.enable = true;
  programs.shfmt.useEditorConfig = true;
  settings.formatter.shfmt.includes = [ "**/bashrc" ];

  programs.ormolu.enable = true;
  programs.ormolu.ghcOpts = [ "ImportQualifiedPost" ];

  programs.taplo.enable = true;
}
