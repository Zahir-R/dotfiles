-- C#/Razor via roslyn.nvim (Razor is built into roslyn-ls via its co-hosted extension).
-- The `roslyn-language-server` binary comes from Nix (roslyn-ls in home.nix).
-- The .NET SDK comes from the project's devShell (see templates/dotnet); nvim must be started inside it.

return {
  {
    "seblyng/roslyn.nvim",
    ft = { "cs", "razor" },
    config = function()
      vim.lsp.config("roslyn", {
        settings = {
          -- Only real compiler errors: no IDE*/CA* style analyzers (IDE0011 braces, CA1050, ...)
          ["csharp|background_analysis"] = {
            dotnet_analyzer_diagnostics_scope = "none",
            dotnet_compiler_diagnostics_scope = "openFiles",
          },
          ["csharp|inlay_hints"] = {
            csharp_enable_inlay_hints_for_implicit_object_creation = true,
            csharp_enable_inlay_hints_for_implicit_variable_types = true,
          },
          ["csharp|code_lens"] = { dotnet_enable_references_code_lens = true },
        },
      })
      require("roslyn").setup()
    end,
  },
}


