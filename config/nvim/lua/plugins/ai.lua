-- AI assistance.
--   * Ghost-text completion: Copilot (default) or Minuet (alternative provider), one active at a time.
--     <leader>aT toggles completion on/off, <leader>aP switches provider. Insert-mode keys act on
--     whichever provider is active (the plugins' own keymaps are disabled so they can't collide).
--   * Chat panels: Claude Code (claudecode.nvim) and opencode (opencode.nvim) in terminal splits.
-- Keys live under <leader>a. Binaries (copilot-language-server, claude, opencode) come from home.nix.
-- Auth is manual: `:Copilot auth`; Minuet needs CODESTRAL_API_KEY (or switch its provider) in the env.

vim.g.ai_completion = vim.g.ai_completion or "copilot" -- "copilot" | "minuet"
vim.g.ai_completion_on = vim.g.ai_completion_on == nil and true or vim.g.ai_completion_on

-- Both plugins read a buffer-local flag to decide whether to auto-suggest; drive it from one place.
local function apply(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  local on = vim.g.ai_completion_on
  vim.b[buf].copilot_suggestion_auto_trigger = on and vim.g.ai_completion == "copilot"
  vim.b[buf].minuet_virtual_text_auto_trigger = on and vim.g.ai_completion == "minuet"
end

local function apply_all()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    apply(buf)
  end
  -- hide any suggestion that is currently showing
  local ok, copilot = pcall(require, "copilot.suggestion")
  if ok then
    pcall(copilot.dismiss)
  end
  local ok2, minuet = pcall(require, "minuet.virtualtext")
  if ok2 then
    pcall(minuet.action.dismiss)
  end
end

local function status()
  return ("AI completion: %s (%s)"):format(vim.g.ai_completion, vim.g.ai_completion_on and "on" or "off")
end

vim.api.nvim_create_autocmd({ "BufEnter", "BufReadPost", "BufNewFile" }, {
  group = vim.api.nvim_create_augroup("ai_completion_flags", { clear = true }),
  callback = function(args)
    apply(args.buf)
  end,
})

-- run the same action on whichever provider is active
local function act(name)
  return function()
    if vim.g.ai_completion == "copilot" then
      local ok, s = pcall(require, "copilot.suggestion")
      if ok then
        s[name]()
      end
    else
      local ok, v = pcall(require, "minuet.virtualtext")
      if ok and v.action[name] then
        v.action[name]()
      end
    end
  end
end

vim.keymap.set("i", "<M-l>", act("accept"), { desc = "AI: accept suggestion" })
vim.keymap.set("i", "<M-w>", act("accept_word"), { desc = "AI: accept word" })
vim.keymap.set("i", "<M-L>", act("accept_line"), { desc = "AI: accept line" })
vim.keymap.set("i", "<M-]>", act("next"), { desc = "AI: next suggestion" })
vim.keymap.set("i", "<M-[>", act("prev"), { desc = "AI: previous suggestion" })
vim.keymap.set("i", "<C-]>", act("dismiss"), { desc = "AI: dismiss suggestion" })

vim.keymap.set("n", "<leader>aT", function()
  vim.g.ai_completion_on = not vim.g.ai_completion_on
  apply_all()
  vim.notify(status(), vim.log.levels.INFO, { title = "AI" })
end, { desc = "AI completion on/off" })

vim.keymap.set("n", "<leader>aP", function()
  vim.g.ai_completion = vim.g.ai_completion == "copilot" and "minuet" or "copilot"
  vim.g.ai_completion_on = true
  apply_all()
  vim.notify(status(), vim.log.levels.INFO, { title = "AI" })
end, { desc = "AI completion: switch provider" })

-- hide ghost text while blink.cmp's menu is open
vim.api.nvim_create_autocmd("User", {
  pattern = "BlinkCmpMenuOpen",
  callback = function()
    vim.b.copilot_suggestion_hidden = true
  end,
})
vim.api.nvim_create_autocmd("User", {
  pattern = "BlinkCmpMenuClose",
  callback = function()
    vim.b.copilot_suggestion_hidden = false
  end,
})

local opencode_cmd = "opencode"
local opencode_term = { win = { position = "right", enter = false } }

return {
  {
    "zbirenbaum/copilot.lua",
    cmd = "Copilot",
    event = "InsertEnter",
    opts = {
      panel = { enabled = false },
      suggestion = {
        enabled = true,
        auto_trigger = true,
        keymap = { accept = false, accept_word = false, accept_line = false, next = false, prev = false, dismiss = false },
      },
      -- language server from Nix; the plugin's own runtime download doesn't work well on NixOS
      server = { type = "binary", custom_server_filepath = vim.fn.exepath("copilot-language-server") },
    },
  },

  {
    "milanglacier/minuet-ai.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      provider = "codestral", -- free tier; needs CODESTRAL_API_KEY. Alternatives: "gemini" (GEMINI_API_KEY), "openai_fim_compatible" + ollama
      virtualtext = {
        auto_trigger_ft = {},
        keymap = {
          accept = false,
          accept_line = false,
          accept_word = false,
          accept_n_lines = false,
          next = false,
          prev = false,
          dismiss = false,
        },
      },
    },
  },

  {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    config = true,
    cmd = {
      "ClaudeCode",
      "ClaudeCodeFocus",
      "ClaudeCodeSelectModel",
      "ClaudeCodeAdd",
      "ClaudeCodeSend",
      "ClaudeCodeTreeAdd",
      "ClaudeCodeStatus",
      "ClaudeCodeStart",
      "ClaudeCodeStop",
      "ClaudeCodeDiffAccept",
      "ClaudeCodeDiffDeny",
    },
    keys = {
      { "<leader>a", nil, desc = "+ai" },
      { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Claude Code (toggle)" },
      { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Claude Code (focus)" },
      { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Claude Code (resume)" },
      { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Claude Code (continue)" },
      { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Claude Code: select model" },
      { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Claude Code: add this buffer" },
      { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Claude Code: send selection" },
      { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Claude Code: accept diff" },
      { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Claude Code: deny diff" },
    },
  },

  {
    "NickvanDyke/opencode.nvim",
    dependencies = { "folke/snacks.nvim" },
    init = function()
      vim.o.autoread = true -- opencode edits files on disk; reload them
      vim.g.opencode_opts = {
        server = {
          start = function()
            require("snacks.terminal").open(opencode_cmd, opencode_term)
          end,
        },
      }
    end,
    keys = {
      {
        "<leader>ao",
        function()
          require("snacks.terminal").toggle(opencode_cmd, opencode_term)
        end,
        desc = "opencode (toggle)",
      },
      {
        "<leader>ax",
        function()
          require("opencode").ask("@this: ")
        end,
        mode = { "n", "x" },
        desc = "opencode: ask about this",
      },
      {
        "<leader>aX",
        function()
          require("opencode").select()
        end,
        mode = { "n", "x" },
        desc = "opencode: actions",
      },
    },
  },
}
