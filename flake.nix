{
  description = "komar NixOS";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    systems.url = "github:nix-systems/default-linux";
    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixgl = {
      url = "github:nix-community/nixGL";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };
    grub-themes = {
      url = "github:vinceliuice/grub2-themes";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    direnv-instant = {
      url = "github:Mic92/direnv-instant";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
    fshf = {
      url = "github:komar007/fshf";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    comma = {
      url = "github:nix-community/comma";
      inputs.utils.follows = "flake-utils";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    kex = {
      url = "github:komar007/kex";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hm-netrc = {
      url = "github:komar007/hm-netrc";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
      inputs.treefmt-nix.follows = "treefmt-nix";
      inputs.home-manager.follows = "home-manager";
      inputs.sops-nix.follows = "sops-nix";
    };
    hm-mutable-files = {
      url = "github:komar007/hm-mutable-files";
      inputs.systems.follows = "systems";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dot-nvim = {
      url = "github:komar007/dot-nvim";
      inputs.flake-utils.follows = "flake-utils";
      inputs.treefmt-nix.follows = "treefmt-nix";
      inputs.systems.follows = "systems";
      inputs.home-manager.follows = "home-manager";
    };
    dot-tmux = {
      url = "github:komar007/dot-tmux";
      inputs.flake-utils.follows = "flake-utils";
      inputs.treefmt-nix.follows = "treefmt-nix";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    { self, ... }@inputs:
    let
      lib = inputs.nixpkgs.lib;
      utils = import ./utils.nix inputs;

      nixosConfigurations =
        let
          nixos = utils.nixosConfiguration;
        in
        {
          nixos-thnkctre = nixos "thinkcentre" "x86_64-linux";
          nixos-frmwrk = nixos "framework" "x86_64-linux";
          nixos-mtrybus = nixos "work" "x86_64-linux";
        };

      homeConfigurations =
        isCheck:
        let
          home = utils.homeConfiguration isCheck;
          nixosUsersFor = cfg: self.nixosConfigurations.${cfg}.config.users.users;
          komarAt = cfg: (nixosUsersFor cfg).komar;
        in
        {
          "komar@nixos-thnkctre" = home "thinkcentre" "x86_64-linux" (komarAt "nixos-thnkctre");
          "komar@nixos-frmwrk" = home "framework" "x86_64-linux" (komarAt "nixos-frmwrk");
          "komar@nixos-mtrybus" = home "work" "x86_64-linux" (komarAt "nixos-mtrybus");
          minimal = home "minimal" "x86_64-linux" null;
        };

      homeManagerBuildChecks =
        system:
        lib.mapAttrs' (name: config: lib.nameValuePair "home-manager-${name}" config.activationPackage) (
          utils.filterSystem system (homeConfigurations true)
        );
      nixosBuildChecks =
        system:
        lib.mapAttrs' (
          name: config: lib.nameValuePair "nixos-${name}" config.config.system.build.toplevel
        ) (utils.filterSystem system nixosConfigurations);

      treefmtEval = utils.eachSystem (_: pkgs: inputs.treefmt-nix.lib.evalModule pkgs ./treefmt.nix);
    in
    {
      inherit nixosConfigurations;
      homeConfigurations = homeConfigurations false;

      devShells = utils.eachSystem (
        _: pkgs: {
          default = pkgs.mkShell {
            buildInputs = [
              (pkgs.haskellPackages.ghcWithPackages (
                haskellPackages: with haskellPackages; [
                  xmonad
                  xmonad-contrib
                  aeson
                ]
              ))
              # HLS cannot work with GHC from a different nixpkgs build because of ABI
              # incompatibility, even if the versions match, so it is provided here and the editor
              # is expected to pick it up from PATH.
              pkgs.haskell-language-server
            ];
          };
        }
      );

      formatter = utils.eachSystem (system: _: treefmtEval.${system}.config.build.wrapper);
      checks = utils.eachSystem (
        system: pkgs:
        {
          formatting = treefmtEval.${system}.config.build.check self;
          typos = pkgs.runCommand "typos-check" {
            nativeBuildInputs = [ pkgs.typos ];
          } "cd ${self} && typos . && touch $out";
        }
        // homeManagerBuildChecks system
        // nixosBuildChecks system
      );
    };
}
