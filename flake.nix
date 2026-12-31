{
  description = "youngker's nix-config";

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    darwin.inputs.nixpkgs.follows = "nixpkgs";
    darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    emacs-overlay.url = "github:nix-community/emacs-overlay";
    ewm.inputs.nixpkgs.follows = "nixpkgs";
    ewm.url = "https://codeberg.org/ezemtsov/ewm/archive/master.tar.gz";
    hardware.url = "github:nixos/nixos-hardware";
    home.inputs.nixpkgs.follows = "nixpkgs";
    home.url = "github:nix-community/home-manager/release-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    rust-overlay.url = "github:oxalica/rust-overlay";
    nixos-wsl.url = "github:nix-community/NixOS-WSL";
    nixos-wsl.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      self,
      nixpkgs,
      home,
      darwin,
      ...
    }@inputs:
    let
      inherit (self) outputs;
      lib = nixpkgs.lib // home.lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      eachSystem = f: lib.genAttrs systems (system: f mkPkgs.${system});
      mkPkgs = lib.genAttrs systems (
        system:
        import nixpkgs {
          inherit system;
          overlays = [
            self.overlays.additions
            self.overlays.modifications
            self.overlays.flake-inputs
            self.overlays.unstable-packages
            inputs.emacs-overlay.overlay
            inputs.rust-overlay.overlays.default
          ]
          # emacs31-pwayl for EWM
          ++ lib.optional (lib.hasSuffix "-linux" system) inputs.ewm.overlays.default;
          config.allowUnfree = true;
          config.allowBroken = true;
        }
      );
      mkModules =
        path:
        # Keep modules as paths so that the module system can deduplicate imports.
        lib.mapAttrs (name: _: path + "/${name}") (
          lib.filterAttrs (
            name: type: type == "directory" && builtins.pathExists (path + "/${name}/default.nix")
          ) (builtins.readDir path)
        );

      homeModuleList = builtins.attrValues self.homeModules;

      mkNixos =
        {
          system,
          path,
          isWsl ? false,
        }:
        nixpkgs.lib.nixosSystem {
          pkgs = mkPkgs.${system};
          specialArgs = {
            inherit inputs outputs isWsl;
          };
          modules = builtins.attrValues self.nixosModules ++ [
            path
            home.nixosModules.home-manager
          ];
        };

      mkHomeModule = path: _: {
        imports = [ path ] ++ homeModuleList;
      };

      mkHome =
        { system, path }:
        home.lib.homeManagerConfiguration {
          pkgs = mkPkgs.${system};
          extraSpecialArgs = {
            inherit inputs outputs;
          };
          modules = [ path ] ++ homeModuleList;
        };
    in
    {
      nixosModules = mkModules ./modules/nixos;
      darwinModules = mkModules ./modules/darwin;
      homeModules = mkModules ./modules/home;

      overlays = import ./overlays { inherit inputs; };

      packages = eachSystem (pkgs: import ./packages { inherit pkgs; });
      devShells = eachSystem (pkgs: import ./shell.nix { inherit pkgs; });
      formatter = eachSystem (pkgs: pkgs.nixfmt-tree);

      checks = {
        x86_64-linux = {
          nixos-x86_64 = self.nixosConfigurations.nixos-x86_64.config.system.build.toplevel;
          nixos-wsl = self.nixosConfigurations.nixos-wsl.config.system.build.toplevel;
          home-linux = self.homeConfigurations.linux.activationPackage;
        };
        aarch64-linux = {
          nixos-aarch64 = self.nixosConfigurations.nixos-aarch64.config.system.build.toplevel;
          home-asahi = self.homeConfigurations.asahi.activationPackage;
        };
        aarch64-darwin = {
          macos = self.darwinConfigurations.macos.system;
        };
      };

      nixosConfigurations = {
        nixos-x86_64 = mkNixos {
          system = "x86_64-linux";
          path = ./nixos/x86_64;
        };

        nixos-aarch64 = mkNixos {
          system = "aarch64-linux";
          path = ./nixos/aarch64;
        };

        nixos-wsl = mkNixos {
          system = "x86_64-linux";
          path = ./nixos/wsl;
          isWsl = true;
        };
      };

      darwinConfigurations = {
        macos = darwin.lib.darwinSystem {
          pkgs = mkPkgs.aarch64-darwin;
          specialArgs = {
            inherit inputs outputs;
          };
          modules = builtins.attrValues self.darwinModules ++ [
            ./darwin
            home.darwinModules.home-manager
          ];
        };
      };

      lib.user = import ./user.nix;

      lib.homeConfigurations = {
        darwin = mkHomeModule ./home/darwin.nix;
        nixos-x86_64 = mkHomeModule ./home/linux.nix;
        nixos-aarch64 = mkHomeModule ./home/aarch64.nix;
        nixos-wsl = mkHomeModule ./home/wsl.nix;
      };

      homeConfigurations = {
        linux = mkHome {
          system = "x86_64-linux";
          path = ./home/linux.nix;
        };

        asahi = mkHome {
          system = "aarch64-linux";
          path = ./home/asahi.nix;
        };
      };

      templates = {
        default = self.templates.full;
        full = {
          path = ./.;
          description = "default template";
        };
      }
      // import ./templates;
    };
}
