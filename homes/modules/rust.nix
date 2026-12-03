{ pkgs, ... }:
{
  home.packages =
    let
      latestStableRust = pkgs.rust-bin.stable."1.100.1".default.override {
        extensions = [
          "rust-src"
          "rust-analyzer"
        ];
        targets = [
          "x86_64-unknown-linux-gnu"
          "x86_64-unknown-linux-musl"
        ];
      };
    in
    with pkgs;
    [
      latestStableRust

      cargo-machete
      cargo-nextest
      cargo-binstall
      bacon
    ];
}
