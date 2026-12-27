{
  lib,
  pkgs,
  config,
  ...
}:

with pkgs;
stdenv.mkDerivation rec {
  pname = "Clj-opengrok";
  version = "1.15.1";

  src = fetchurl {
    url = "https://github.com/youngker/clj-opengrok/releases/download/${version}/clj-opengrok.zip";
    sha256 = "sha256-xx7nnC1kYNOeHTYKTiRWeS7B9idMAxq1O1BYT+b2XEk=";
  };

  buildInputs = [ unzip ];

  setSourceRoot = "sourceRoot=`pwd`";

  installPhase = ''
    mkdir -p "$out/bin"
    cp clj-opengrok "$out/bin"
  '';
}
