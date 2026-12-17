# Unity dev shell: Unity Hub + a .NET SDK for editor tooling (Roslyn). Newest from nixpkgs-unstable.
# The Unity EDITOR itself is installed by Unity Hub, not by Nix. See templates/README.md in the repo
{
  # Only used by `nix-shell` / `use nix` (the non-flake route); flake.nix passes its own `pkgs`.
  # "nixos-unstable" is a branch name = always the newest. To PIN this project to one nixpkgs
  # revision, replace it with a commit hash and fill in `sha256` (see ../README.md, "Pinning").
  pin ? {
    rev = "nixos-unstable";
    sha256 = null;
  },
  pkgs ? import (builtins.fetchTarball (
    { url = "https://github.com/NixOS/nixpkgs/archive/${pin.rev}.tar.gz"; }
    // (if pin.sha256 == null then { } else { inherit (pin) sha256; })
  )) { config.allowUnfree = true; },
}:
let
  # Unity compiles your game with its own Mono/C#; this SDK is only for the editor tooling (Roslyn /
  # dotnet CLI, analyzers, shared netstandard2.1 libraries).
  dotnet = pkgs.dotnetCorePackages.combinePackages (
    with pkgs.dotnetCorePackages;
    [
      sdk_11_0
      sdk_10_0
    ]
  );
in
pkgs.mkShell {
  packages = [
    pkgs.unityhub # unfree; allowed by this template
    dotnet
    pkgs.git-lfs # Unity projects usually keep large assets in LFS
  ];
  DOTNET_ROOT = "${dotnet}/share/dotnet";
  DOTNET_CLI_TELEMETRY_OPTOUT = "1";
  DOTNET_NOLOGO = "1";
}
