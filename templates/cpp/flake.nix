{
  description = "C++ project built with CMake and Clang";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    utils.url = "github:numtide/flake-utils";
  };

  outputs =
    { nixpkgs, utils, ... }:
    utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        stdenv = pkgs.clangStdenv;
      in
      {
        # CMakeLists.txt needs an install() rule, e.g.
        #   install(TARGETS no-name)
        packages.default = stdenv.mkDerivation {
          pname = "no-name";
          version = "0.1.0";
          src = ./.;
          nativeBuildInputs = [ pkgs.cmake ];
          meta.mainProgram = "no-name";
        };

        devShells.default = (pkgs.mkShell.override { inherit stdenv; }) {
          packages = with pkgs; [
            clang-analyzer
            clang-tools
            cmake
          ];
        };

        formatter = pkgs.nixfmt-tree;
      }
    );
}
