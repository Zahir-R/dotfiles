-- tsserver resolves the plugin from <location>/node_modules/@vue/typescript-plugin
local function vue_plugin_path()
  local exe = vim.fn.exepath("vue-language-server")
  if exe == "" then
    return nil
  end
  local root = vim.fn.fnamemodify(vim.fn.resolve(exe), ":h:h")
  return root .. "/lib/language-tools/packages/language-server"
end

local vue_plugin = vue_plugin_path()

return {
  {
    "mason-org/mason-lspconfig.nvim",
    enabled = false,
    opts = {
      automatic_installation = false,
      ensure_installed = {},
    },
  },
  {
    "mason-org/mason.nvim",
    enabled = false,
    opts = {
      auto_install = false,
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clangd = {},
        lua_ls = {
          settings = {
            Lua = {
              runtime = {
                version = "LuaJIT",
              },
              diagnostics = {
                globals = { "love", "vim" },
              },
              workspace = {
                library = {
                  "${3rd}/love2d/library",
                },
                checkThirdParty = false,
              },
              telemetry = { enable = false },
            },
          },
        },
        nil_ls = {},
        bashls = {},
        -- Godot's editor is the language server; port matches Editor Settings > Network > Language Server
        -- (set to 6008 there; lspconfig's default is 6005)
        gdscript = {
          cmd = vim.lsp.rpc.connect("127.0.0.1", tonumber(os.getenv("GDScript_Port") or 6008)),
        },
        csharp_ls = false, -- replaced by roslyn.nvim (see dotnet.lua)
        omnisharp = false,
        vtsls = {
          filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
          settings = {
            vtsls = {
              tsserver = {
                globalPlugins = vue_plugin and {
                  {
                    name = "@vue/typescript-plugin",
                    location = vue_plugin,
                    languages = { "vue" },
                    configNamespace = "typescript",
                    enableForWorkspaceTypeScriptVersions = true,
                  },
                } or {},
              },
            },
          },
        },
        vue_ls = {},
        eslint = {},
        tailwindcss = {},
        html = {},
        cssls = {},
        jsonls = {},
        emmet_language_server = {},
        glsl_analyzer = {},
        marksman = {},
        -- coursework folders in ~/htdocs usually have no composer.json/.git: fall back to the file's folder
        phpactor = {
          root_dir = function(bufnr, on_dir)
            on_dir(
              vim.fs.root(bufnr, { "composer.json", ".git", ".phpactor.json", ".phpactor.yml" })
                or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
            )
          end,
        },
        pyright = {
          settings = {
            python = {
              analysis = {
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = "openFilesOnly",
              }
            }
          }
        },
      },
    },
  },
}

