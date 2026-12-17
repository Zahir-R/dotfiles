{
  description = ".NET devShell (Godot C#, Unity, ASP.NET, Blazor) — gives nvim/roslyn an SDK";

  # "nixpkgs" resolves through the system flake registry (same revision as the NixOS config)
  inputs.nixpkgs.url = "nixpkgs";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        # Godot 4.x C# targets net8.0. For ASP.NET/Blazor on .NET 10 use dotnet-sdk_10 instead.
        packages = [ pkgs.dotnet-sdk_8 ];
        DOTNET_CLI_TELEMETRY_OPTOUT = "1";
        DOTNET_NOLOGO = "1";
      };
    };
}
