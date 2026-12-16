{
  pkgs ? import <nixpkgs> { },
}:

let
  # Build modified BIRD
  bird = pkgs.stdenv.mkDerivation rec {
    pname = "bird";
    version = "3.1.2-dtn0.1.0";

    src = ../.;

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

  # Example default bird config
  defaultConfig = pkgs.writeTextFile {
    name = "bird-config";
    destination = "/etc/bird/bird.conf";
    text = ''
      # Example BIRD config
      log syslog all;
      debug protocols all;
      router id 62.168.0.1;

      protocol device {}

      eid table space;

      protocol static {
       eid { export all; };
       route "ipn":"5.1" via 192.168.100.223;
      }

      protocol bgp {
       local as 65000;
       neighbor 192.168.100.169 as 65001;
       hold time 0;

       eid {
        import all;
        export all;
       };
      }
    '';
  };

  # Build container image
  image = pkgs.dockerTools.buildImage {
    name = "bird";
    tag = bird.version;
    copyToRoot = pkgs.buildEnv {
      name = "bird-root";
      paths = [
        bird
        defaultConfig
        (pkgs.runCommand "bird-run-dir" { } ''
          mkdir -p $out/run/bird
          touch $out/run/bird/.keep
        '') # .keep is so that Nix doesn't remove the directory
      ];
      pathsToLink = [
        "/bin"
        "/etc"
        "/var"
        "/run"
      ];
    };
    config = {
      Cmd = [
        "bird"
        "-c"
        "/etc/bird/bird.conf"
        "-d"
      ];
    };
  };

in
{
  inherit bird image;
}
