{
  description = "NixOS configuration with flakes";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Agenix
    agenix.url = "github:ryantm/agenix";

    # noctalia
    noctalia.url = "github:noctalia-dev/noctalia";

    # mangowm
    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    blender-bin = {
      url = "github:edolstra/nix-warez?dir=blender";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      agenix,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations = {
        # desktop
        sylphiette = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            # ./machines/sylphiette/configuration.nix
            ./machines/sylphiette
            agenix.nixosModules.default

            {

              environment.systemPackages = [ agenix.packages.${system}.default ];
            }

            # make home-manager as a module of nixos
            # so that home-manager configuration will be deployed automatically when executing `nixos-rebuild switch`
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "bak";

              # home-manager.users.nekomangini = import ./home.nix;
              # home-manager.users.nekomangini = import ./modules/home-manager/profiles/desktop.nix;
              home-manager.users.nekomangini = import ./machines/sylphiette/home.nix;
              home-manager.extraSpecialArgs = { inherit inputs; };
              home-manager.sharedModules = [ agenix.homeManagerModules.default ];
            }
          ];
        };
      };

      homeConfigurations.roxy = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
        extraSpecialArgs = { inherit inputs; };
        modules = [
          ./machines/roxy/home.nix
          { targets.genericLinux.enable = true; }
        ];
      };
    };
}
