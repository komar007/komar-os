{ ... }:
{
  programs.readline.enable = true;
  programs.readline.extraConfig = ''
    set expand-tilde off
  '';
}
