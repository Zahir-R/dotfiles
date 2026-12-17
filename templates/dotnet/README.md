# dotnet devShell

Neovim's C# language server (Roslyn) needs a .NET SDK in the environment where `nvim` starts,
otherwise it fails with "No .NET SDKs were found" (false errors, no `K`/`gd`).

This is one shared devShell (`dotnet-sdk_8`; edit `flake.nix` for another SDK). To use it in any
project (Godot C#, Unity, ASP.NET, Blazor...), add a single line to the project's `.envrc`:

    echo 'use flake path:/etc/nixos/templates/dotnet' > <project>/.envrc
    direnv allow <project>

direnv (with nix-direnv) then loads the SDK whenever you `cd` into the project, so `nvim`,
`dotnet build`, etc. all see it. No flake files are added to the project itself.
The `.envrc` is the only new file; add it to the project's .gitignore if you don't want it committed.
