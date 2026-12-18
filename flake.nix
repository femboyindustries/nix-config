{
  description = "Amalgamated, Bespoke Frosted Flakes";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    nixpkgs-master.url = "nixpkgs/master";

    nixos-hardware.url = "github:nixos/nixos-hardware";

    post-cohost-blogger.url = "git+https://git.oat.zone/oat/post-cohost-blogger";

    nlw-api.url = "git+https://git.oat.zone/oat/nlw-api";
    cardgen.url = "git+https://git.oat.zone/oat/cardgen";
    gd-icon-renderer-web.url = "github:oatmealine/gd-icon-renderer-web";

    following-shim.url = "git+https://tangled.org/oat.zone/following-shim";

    ozone.url = "git+https://tangled.org/cool-handle.ebil.club/ozone-nix";
    ozone.inputs.nixpkgs.follows = "nixpkgs"; # TODO: remove once flake updates to a ver that has #603772 merged
  };

  outputs = inputs @ { self, nixpkgs, nixpkgs-master, ... }:
    let
      system = "x86_64-linux";

      lib = import ./lib { inherit pkgs inputs; lib = nixpkgs.lib; };
      inherit (lib._) mapModules mapModulesRec mkHost;

      mkPkgs = pkgs: overlays: import pkgs {
        inherit system;
        config.allowUnfree = true;
        #overlays = overlays ++ (lib.attrValues self.overlays);
        overlays = overlays;
      };

      pkgs = mkPkgs nixpkgs [ self.overlay ];
    in {
      packages."${system}" = mapModules ./packages (p: pkgs.callPackage p { });
      overlay = final: prev: {
        _ = self.packages."${system}";
        master = mkPkgs nixpkgs-master [];
      };
      #overlays = mapModules ./overlays import;
      nixosModules = mapModulesRec ./modules import;
      nixosConfigurations = mapModules ./hosts (host: mkHost host { inherit system; });
    };
}
