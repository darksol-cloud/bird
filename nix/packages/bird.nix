{
  pkgs ? import <nixpkgs> { },
}:

let
  # Build modified BIRD
  bird = pkgs.stdenv.mkDerivation rec {
    pname = "bird";
    version = "3.1.2-dtn0.1.0";

    src = ../../.;

    nativeBuildInputs = [
      pkgs.autoreconfHook
      pkgs.flex
      pkgs.bison
    ];
    buildInputs = [
      pkgs.readline
      pkgs.libssh
    ];

    patches = [
      ./dont-create-sysconfdir-2.patch
    ];

    CPP = "${pkgs.stdenv.cc.targetPrefix}cpp -E";

    configureFlags = [
      "--localstatedir=/var"
      "--runstatedir=/run/bird"
    ];

    meta = {
      description = "DTN-capable Modified BIRD Internet Routing Daemon";
      homepage = "https://bird.nic.cz/";
      license = pkgs.lib.licenses.gpl2Plus;
      platforms = pkgs.lib.platforms.linux;
    };
  };
in
bird
