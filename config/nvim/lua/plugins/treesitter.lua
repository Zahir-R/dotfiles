return {
  "nvim-treesitter/nvim-treesitter",
  opts = {
    auto_install = false,
    -- merged with LazyVim's defaults; missing parsers are compiled on startup
    ensure_installed = {
      "razor",
      "vue",
      "css",
      "scss",
      "php",
      "sql",
      "gdscript",
      "godot_resource",
      "glsl",
      "hlsl",
      "gdshader",
      "wgsl",
      "nix",
    },
    hightlight = {
      enable = true,
      additional_vim_regex_highlighting = false,
    },
  },
}
