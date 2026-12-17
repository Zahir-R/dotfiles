# Fullstack dev shell. Newest versions from nixpkgs-unstable.
# Usage, pinning and updating: see templates/README.md in the repo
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
  inherit (pkgs) lib;

  # ---- 1. Choose what this project uses -----------------------------------------------
  # any combination of: "vue" "nuxt" "blazor"  +  "dotnet" "python" "node"
  parts = [ "nuxt" "dotnet" ];

  # ---- 2. Versions: the newest available. Step down here if a dependency isn't ready. ----
  node = pkgs.nodejs_latest; # pkgs.nodejs = the LTS line
  python = pkgs.python315; # pkgs.python314 = previous release
  # SDK 11 is the default; SDK 10 (LTS) stays available for tools/projects that still target it
  dotnet = pkgs.dotnetCorePackages.combinePackages (
    with pkgs.dotnetCorePackages;
    [
      sdk_11_0
      sdk_10_0
    ]
  );

  known = [ "vue" "nuxt" "blazor" "dotnet" "python" "node" ];
  unknown = builtins.filter (p: !(builtins.elem p known)) parts;
  has = p: builtins.elem p parts;
  needNode = has "vue" || has "nuxt" || has "node";
  needDotnet = has "blazor" || has "dotnet";
  needPython = has "python";
in
assert lib.assertMsg (unknown == [ ])
  "templates: unknown part(s) [ ${toString unknown} ]; allowed here: [ ${toString known} ]";
pkgs.mkShell (
  {
    packages =
      lib.optionals needNode [
        node
        pkgs.pnpm
      ]
      ++ lib.optionals needDotnet [
        dotnet
        pkgs.dotnet-ef # EF Core CLI (built for .NET 10; for EF 11 projects use: dotnet tool install dotnet-ef)
      ]
      ++ lib.optionals needPython [
        python
        pkgs.uv
        pkgs.ruff
      ];
  }
  // lib.optionalAttrs needDotnet {
    # nvim's Roslyn (and the dotnet CLI) find the SDKs through these
    DOTNET_ROOT = "${dotnet}/share/dotnet";
    DOTNET_CLI_TELEMETRY_OPTOUT = "1";
    DOTNET_NOLOGO = "1";
  }
  // lib.optionalAttrs needPython {
    # use the Nix python and never download one (downloaded interpreters don't run on NixOS)
    UV_PYTHON = "${python}/bin/python";
    UV_PYTHON_DOWNLOADS = "never";
  }
)
