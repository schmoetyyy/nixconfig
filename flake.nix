{
  description = "Nixos flake with Home Manager";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    qylock = {
      url = "github:Darkkal44/qylock";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak?ref=v0.7.0";
    epic-games-launcher.url = "github:danielbodart/epic-games-launcher";
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs:
  {
    nixosConfigurations.snowline = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ./configuration.nix

        inputs.chaotic.nixosModules.default
        inputs.qylock.nixosModules.default
        {
          services.displayManager.sddm.enable = true;
          #services.displayManager.sddm.wayland.enable = true;

          programs.qylock = {
            enable = true;
            theme = "women-umbrella";
            sddm.enable = true;
            quickshell.enable = true;
          };
        }

        # Sober (Roblox) via declarative Flatpak
        inputs.nix-flatpak.nixosModules.nix-flatpak
        {
          services.flatpak = {
            enable = true;
            packages = [ "org.vinegarhq.Sober" ];
          };
        }

        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            users.schmoetyyy = import ./home/qhd.nix;
            backupFileExtension = "backup";
            extraSpecialArgs = { inherit inputs; };
          };
        }
      ];
    };
  };
}
