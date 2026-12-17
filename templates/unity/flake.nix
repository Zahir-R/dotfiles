{
  description = "Unity dev shell: Unity Hub and a .NET SDK for editor tooling";

  # Newest nixpkgs. flake.lock (created on first use) pins the exact revision: commit it.
  #   newer:               nix flake update
  #   a specific revision: nix flake lock --override-input nixpkgs github:NixOS/nixpkgs/<commit>
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      devShells.${system}.default = import ./shell.nix { inherit pkgs; };
    };
}
