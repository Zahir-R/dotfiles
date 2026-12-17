{
  description = "Shared .NET devShell (newest SDKs) — referenced by projects via .envrc: use flake path:<path-to-this-repo>/templates/dotnet";

  # "nixpkgs" resolves through the system flake registry (same revision as the NixOS config), so this
  # shell adds no extra nixpkgs download. For a per-project pin, use one of the other templates.
  inputs.nixpkgs.url = "nixpkgs";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      # SDK 11 is the default; 10 (LTS) and 8 (Godot 4.x default target) stay available
      dotnet = pkgs.dotnetCorePackages.combinePackages (
        with pkgs.dotnetCorePackages;
        [
          sdk_11_0
          sdk_10_0
          sdk_8_0
        ]
      );
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [ dotnet ];
        DOTNET_ROOT = "${dotnet}/share/dotnet";
        DOTNET_CLI_TELEMETRY_OPTOUT = "1";
        DOTNET_NOLOGO = "1";
      };
    };
}
