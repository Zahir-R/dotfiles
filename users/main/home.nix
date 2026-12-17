{
  pkgs,
  settings,
  inputs,
  ...
}:
{
  imports = [
    inputs.android-nixpkgs.hmModule
  ];
  home.username = settings.username;
  home.homeDirectory = "/home/${settings.username}";
  home.stateVersion = "26.05";

  home.file = {
    ".config/hypr/hyprland.lua".source = ../../config/hypr/hyprland.lua;
  };

  home.packages = with pkgs; [
    fzf
    grim
    awww
    tree-sitter
    (vimPlugins.nvim-treesitter.withAllGrammars)

    clang-tools
    cppcheck

    obs-studio
    pyright
    basedpyright

    lua-language-server
    nil
    bash-language-server
    opencode
    (symlinkJoin {
      name = "discord-ptb-wayland";
      paths = [ discord-ptb ];
      buildInputs = [ makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/DiscordPTB \
          --add-flags "--enable-features=UseOzonePlatform,WaylandWindowDecorations --ozone-platform=wayland --enable-wayland-ime --use-gl=egl --disable-gpu-memory-buffer-video-frames"
      '';
    })

    gaphor
    nodejs_24
    pnpm
    uv
    feh
    mpv
    visidata
    droidcam
    lazygit
    just
    sqlite
    xh

    vtsls
    eslint
    prettierd
    vue-language-server
    tailwindcss-language-server
    vscode-langservers-extracted
    emmet-language-server

    roslyn-ls
    netcoredbg
    vscode-js-debug

    gdtoolkit_4
    glsl_analyzer
    marksman
    phpactor

    copilot-language-server

    mariadb.client
    postgresql_16
    sqlcmd

    luanti
    claude-code
  ];

  xdg.configFile."nvim".source = ../../config/nvim;
  xdg.configFile."opencode/opencode.jsonc".source = ../../config/opencode/opencode.jsonc;

  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user = {
        name = settings.gitName;
        email = settings.gitEmail;
      };
      core.editor = "nvim";
    };
  };

  # preferences only; the login token (~/.config/gh/hosts.yml) stays local: run `gh auth login`
  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
    settings.git_protocol = "https";
  };

  programs.alacritty = {
    enable = true;
    settings = {
      window = {
        opacity = 0.97;
        padding = {
          x = 10;
          y = 10;
        };
        dynamic_title = true;
      };
      font = {
        size = 10.0;
        normal = {
          family = "JetBrainsMono Nerd Font";
          style = "Regular";
        };
        bold = {
          family = "JetBrainsMono Nerd Font";
          style = "Bold";
        };
        italic = {
          family = "JetBrainsMono Nerd Font";
          style = "Italic";
        };
        bold_italic = {
          family = "JetBrainsMono Nerd Font";
          style = "Bold Italic";
        };
      };
      terminal.shell = {
        program = "${pkgs.zsh}/bin/zsh";
        args = [ "--login" ];
      };
      colors = {
        primary = {
          background = "#1e1e2e";
          foreground = "#cdd6f4";
        };
        normal = {
          black = "#45475a";
          red = "#f38ba8";
          green = "#a6a3a1";
          yellow = "#f9e2af";
          blue = "#89b4fa";
          magenta = "#f5c3e7";
          cyan = "#94e2d5";
          white = "#bac2de";
        };
      };
    };
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.starship = {
    enable = true;
    settings = builtins.fromTOML (builtins.readFile ./starship.toml);
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    history = {
      size = 10000;
      save = 10000;
      path = "$HOME/.zsh_history";
      share = true;
    };
    autosuggestion.enable = true;

    shellAliases = {
      ls = "eza --icons --group-directories-first";
      cat = "bat";
      zconf = "nvim /etc/nixos/users/main/home.nix";
      heroic = "cd \"$HOME\" && heroic";
      steam = "cd $HOME && steam";
      cd = "z";
    };

    initContent = ''
      zreload() {
        local target=''${1:-$(hostname)}
        sudo nixos-rebuild switch --flake /etc/nixos/#"$target" && sudo systemctl restart systemd-hostnamed && exec zsh
      }
    '';

    syntaxHighlighting = {
      enable = true;
      styles = {
        "command" = "fg=#f5c2e7,bold";
        "precommand" = "fg=#f5c2e7,bold";
        "alias" = "fg=#f5c2e7,bold";
        "builtin" = "fg=#f5c2e7,bold";
        "function" = "fg=#f5c2e7,bold";
        "unknown-token" = "fg=#6c7086";
      };
    };
  };

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 24;
  };

  programs.home-manager.enable = true;

  home.enableNixpkgsReleaseCheck = false;
}
