{
  description = "Multi-Host NixOS Flake Infrastructure";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    android-nixpkgs = {
      url = "github:tadfisher/android-nixpkgs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      settings = import ./settings.nix;
      specialArgs = { inherit inputs settings; };
      sharedModules = [
        ./modules/core/base.nix
        ./users/main/user.nix

        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          # move pre-existing unmanaged files aside (foo -> foo.bak) instead of failing the rebuild
          home-manager.backupFileExtension = "bak";
          home-manager.extraSpecialArgs = { inherit inputs settings; };
          home-manager.users.${settings.username} = import ./users/main/home.nix;
        }
      ];
    in
    {
      nixosConfigurations = {
        Desktop = nixpkgs.lib.nixosSystem {
          inherit system specialArgs;
          modules = sharedModules ++ [
            ./hosts/Desktop
            ./profiles/desktop
            ./profiles/nvidia
            ./profiles/gamedev
            ./profiles/games
            ./profiles/webstack
          ];
        };

        Victus = nixpkgs.lib.nixosSystem {
          inherit system specialArgs;
          modules = sharedModules ++ [
            ./hosts/HP_Victus_15
            ./profiles/desktop
            ./profiles/nvidia
            ./profiles/gamedev
            ./profiles/games
            ./profiles/webstack
          ];
        };

        Toshiba = nixpkgs.lib.nixosSystem {
          inherit system specialArgs;
          modules = sharedModules ++ [
            ./hosts/Toshiba_Satellite
            ./profiles/desktop
            ./profiles/webdev
            ./profiles/databases
          ];
        };

        Exo = nixpkgs.lib.nixosSystem {
          inherit system specialArgs;
          modules = sharedModules ++ [
            ./hosts/Exo_Netbook
          ];
        };
      };

      # nix flake init -t /etc/nixos#<name>   (documentation: templates/README.md)
      templates = {
        frontend = {
          path = ./templates/frontend;
          description = "Vue / Nuxt / Blazor dev shell (newest versions)";
        };
        backend = {
          path = ./templates/backend;
          description = ".NET / Python / Node dev shell (newest versions)";
        };
        fullstack = {
          path = ./templates/fullstack;
          description = "Any mix of Vue/Nuxt/Blazor and .NET/Python/Node (newest versions)";
        };
        godot-mono = {
          path = ./templates/godot-mono;
          description = "Godot Mono (C#) dev shell: newest Godot and .NET";
        };
        godot = {
          path = ./templates/godot;
          description = "Godot (GDScript) dev shell: newest Godot, gdtoolkit";
        };
        unity = {
          path = ./templates/unity;
          description = "Unity dev shell: Unity Hub and a .NET SDK for editor tooling";
        };
        dotnet = {
          path = ./templates/dotnet;
          description = "Shared .NET SDK shell (legacy; referenced from project .envrc files)";
        };
      };
    };
}

