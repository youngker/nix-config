{
  description = "Rust project using rust-overlay";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    utils.url = "github:numtide/flake-utils";
    rust-overlay.url = "github:oxalica/rust-overlay";
    rust-overlay.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      nixpkgs,
      utils,
      rust-overlay,
      ...
    }:
    utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [ rust-overlay.overlays.default ];
        };
        rustToolchain = pkgs.rust-bin.beta.latest.default;
        rustPlatform = pkgs.makeRustPlatform {
          cargo = rustToolchain;
          rustc = rustToolchain;
        };
      in
      {
        # Needs Cargo.toml and Cargo.lock; run `cargo init` in the dev shell first.
        packages.default = rustPlatform.buildRustPackage {
          pname = "no-name";
          version = "0.1.0";
          src = ./.;
          cargoLock.lockFile = ./Cargo.lock;
          meta.mainProgram = "no-name";
        };

        devShells.default = pkgs.mkShell {
          packages =
            with pkgs;
            [
              (rustToolchain.override {
                extensions = [
                  "rust-analyzer"
                  "rust-src"
                ];
              })
              eza
              fd
            ]
            ++ lib.optionals stdenv.hostPlatform.isDarwin [ libiconv ];
          shellHook = ''
            alias ls=eza
            alias find=fd
          '';
        };

        formatter = pkgs.nixfmt-tree;
      }
    );
}
