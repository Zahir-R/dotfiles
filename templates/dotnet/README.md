# Shared .NET devShell (legacy entry point)

Gives Neovim's Roslyn (and the `dotnet` CLI) the SDKs 11, 10 and 8 in one combined root.
A project opts in with a single line in its `.envrc`:

    echo 'use flake path:<path-to-this-repo>/templates/dotnet' > <project>/.envrc && direnv allow <project>

For new projects prefer the full templates (`../README.md`): they are copied into the project, can be
pinned per project, and cover Vue/Nuxt/Blazor, Python, Node, Godot and Unity as well.
