{ ... }:
{
  programs.docker-cli.enable = true;
  programs.docker-cli.settings = {
    detachKeys = "ctrl-q,ctrl-q";
  };
}
