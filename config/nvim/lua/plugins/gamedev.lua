-- Game dev: Godot (GDScript/shaders) and Unity (C# via roslyn, HLSL shaders).
vim.filetype.add({
  extension = {
    hlsl = "hlsl",
    hlsli = "hlsl",
    cginc = "hlsl",
    compute = "hlsl",
    -- Godot and Unity both use .shader: Godot projects have project.godot at the root
    shader = function(path)
      if vim.fs.root(path, "project.godot") then
        return "gdshader"
      end
      return "hlsl"
    end,
  },
})

return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        gdscript = { "gdlint" },
      },
    },
  },
}
