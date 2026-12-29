{
  description = "FHS environment for building Android (AOSP)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    utils.url = "github:numtide/flake-utils";
  };

  outputs =
    { nixpkgs, utils, ... }:
    # FHS environments are Linux only, and AOSP ships x86_64 host prebuilts.
    utils.lib.eachSystem [ "x86_64-linux" ] (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default =
          (pkgs.buildFHSEnv {
            name = "android-env";
            targetPkgs =
              pkgs: with pkgs; [
                alsa-lib
                android-tools
                bison
                curl
                expat
                flex
                git
                git-repo
                gnumake
                gnupg
                gperf
                jdk
                libGL
                libx11
                libxcomposite
                libxcursor
                libxdamage
                libxext
                libxfixes
                libxi
                libxrandr
                libxrender
                libxtst
                lzop
                m4
                net-tools
                nspr
                nss
                openssl
                perl
                procps
                pulseaudio
                python3
                schedtool
                unzip
                util-linux
                zip
              ];
            multiPkgs =
              pkgs: with pkgs; [
                zlib
                ncurses5
              ];
            runScript = "bash";
            profile = ''
              export ALLOW_NINJA_ENV=true
              export USE_CCACHE=1
              export ANDROID_JAVA_HOME=${pkgs.jdk.home}
            '';
          }).env;

        formatter = pkgs.nixfmt-tree;
      }
    );
}
