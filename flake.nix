{
  description = "Bogita - Secure password manager with SSH agent integration";

  inputs = {
    nixpkgs.url = "github:NixOs/nixpkgs/nixpkgs-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    rustnix = {
      url = "github:ck3mp3r/flakes?dir=rustnix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {
    self,
    flake-parts,
    ...
  }:
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = ["aarch64-darwin" "aarch64-linux" "x86_64-linux"];
      perSystem = {system, ...}: let
        pkgs = import inputs.nixpkgs {inherit system;};

        cargoToml = fromTOML (builtins.readFile ./Cargo.toml);
        cargoLock = {lockFile = ./Cargo.lock;};

        # Import packaging logic
        packaging = import ./nix/packaging.nix {
          inherit
            inputs
            system
            cargoToml
            cargoLock
            ;
        };
      in {
        inherit (packaging) apps packages;

        devShells = {
          # Main development shell with all tools
          default = import ./nix/devenv.nix {
            inherit pkgs inputs system;
          };

          # Minimal CI shell
          ci = import ./nix/ci.nix {
            inherit pkgs inputs system;
          };
        };

        formatter = pkgs.alejandra;
      };

      flake = {
        overlays.default = final: prev: {
          bogita = self.packages.${prev.stdenv.hostPlatform.system}.default;
        };
      };
    };
}
