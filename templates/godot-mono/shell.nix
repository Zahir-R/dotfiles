# Godot Mono (C#) dev shell. Newest Godot + .NET from nixpkgs-unstable.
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
  # Same launch flags as the system profile (profiles/gamedev/engines.nix): Wayland + NVIDIA offload.
  # Set to true on NVIDIA laptops running Wayland (hybrid graphics).
  nvidiaWayland = false;

  # ONE combined .NET root. The editor runs your game code on the newest runtime it finds, so the
  # project's <TargetFramework> can be net8.0 (Godot 4.7 default), net10.0 or net11.0.
  dotnet = pkgs.dotnetCorePackages.combinePackages (
    with pkgs.dotnetCorePackages;
    [
      sdk_11_0
      sdk_10_0
      sdk_8_0
    ]
  );

  # A small launcher script, not an override: overriding the Godot package would rebuild it from source.
  godot =
    if nvidiaWayland then
      pkgs.writeShellScriptBin "godot4-mono" ''
        unset DRI_PRIME
        export __GLX_VENDOR_LIBRARY_NAME=nvidia __NV_PRIME_RENDER_OFFLOAD=1
        export __VK_LAYER_NV_optimus=NVIDIA_only OGL_DRIVER_NAME=nvidia
        exec ${pkgs.godot-mono}/bin/godot4-mono --display-driver wayland "$@"
      ''
    else
      pkgs.godot-mono;
in
pkgs.mkShell {
  packages = [
    godot
    dotnet
    pkgs.git-lfs
  ];
  DOTNET_ROOT = "${dotnet}/share/dotnet";
  DOTNET_CLI_TELEMETRY_OPTOUT = "1";
  DOTNET_NOLOGO = "1";
  GODOT_BIN = "godot4-mono";

  # An inherited LD_LIBRARY_PATH pointing at newer system libraries makes Godot crash with
  # "GLIBC_x.y not found".
  shellHook = ''
    unset LD_LIBRARY_PATH
  '';
}
