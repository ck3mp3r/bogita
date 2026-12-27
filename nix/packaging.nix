# Packaging logic for bogita
# Uses rustnix.lib.rust.buildTargetOutputs; one call returns packages, checks and pkgs
# cargoToml is the workspace manifest (passed from flake.nix)
{
  inputs,
  system,
  cargoToml,
  cargoLock,
  overlays ? [],
}: let
  # Pre-built release archives, used for the install-from-release package.
  # These are populated after the first release.
  installData = {
    aarch64-darwin = builtins.fromJSON (builtins.readFile ../data/aarch64-darwin.json);
    aarch64-linux = builtins.fromJSON (builtins.readFile ../data/aarch64-linux.json);
    x86_64-linux = builtins.fromJSON (builtins.readFile ../data/x86_64-linux.json);
  };

  build = inputs.rustnix.lib.rust.buildTargetOutputs {
    inherit cargoToml cargoLock overlays system installData;
    nixpkgs = inputs.nixpkgs;
    src = ../.;
    pname = "bogita";
    bundle = true;
  };
in {
  # default, bogita, bundle, install-from-release
  inherit (build) packages;

  # Default app points to the built-from-source binary
  apps = {
    default = {
      type = "app";
      program = "${build.packages.default}/bin/bogita";
    };
  };
}
