{
  description = "IreliaOS";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    #    stylix.url = "github:danth/stylix";
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    sops-nix = {
      url = "github:Marin-Kitagawa/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    keyko = {
      url = "github:Marin-Kitagawa/keyko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    gumcp = {
      url = "github:Marin-Kitagawa/gumcp";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rustyfiles = {
      url = "github:smykoff/rustyfiles.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    prism = {
      url = "github:FortoGraphy/prism-download-manager";
      flake = false;
    };
    ternManifest = {
      url = "https://build.stencil.so/web/tern/latest/tern-build-manifest.txt";
      flake = false;
    };
    ternIcon = {
      url = "https://raw.githubusercontent.com/stencil-hq/tern/main/app/tern/assets/icon/png/tern-512.png";
      flake = false;
    };
    # ghostty = {
    #   url = "github:ghostty-org/ghostty";
    # };
  };

  outputs = {
    nixpkgs,
    nix-flatpak,
    sops-nix,
    keyko,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    host = "Irelia";
    username = "irelia";
  in {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      specialArgs = {
        inherit inputs;
        inherit system;
        inherit host;
        inherit username;
      };
      modules = [
        # inputs.stylix.nixosModules.stylix
        nix-flatpak.nixosModules.nix-flatpak # No need to import this (or any other module installed this way) in any of the other files except in this flake file which the one on which this comment is.
        ./configuration.nix
        sops-nix.nixosModules.sops
        keyko.nixosModules.default
      ];
    };
  };
}
