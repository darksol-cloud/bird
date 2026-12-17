{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  };

  outputs =
    {
      self,
      nixpkgs,
    }:
    {
      packages.x86_64-linux.default = import ./nix/packages/bird.nix {
        pkgs = import nixpkgs { system = "x86_64-linux"; };
      };

      nixosModules.default =
        { ... }:
        {
          imports = [
            ./nix/modules/bird.nix
          ];
        };

      overlays.default = final: prev: {
        bird-dtn = import ./nix/packages/bird.nix { pkgs = final; };
      };
    };
}
