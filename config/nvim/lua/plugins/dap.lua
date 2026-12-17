-- Debugging: netcoredbg (.NET), js-debug (JS/TS), Godot (GDScript). Binaries come from Nix.
return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
      "theHamsta/nvim-dap-virtual-text",
    },
    keys = {
      { "<leader>d", "", desc = "+debug" },
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
      { "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end, desc = "Conditional breakpoint" },
      { "<leader>dc", function() require("dap").continue() end, desc = "Continue / start" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Step into" },
      { "<leader>do", function() require("dap").step_over() end, desc = "Step over" },
      { "<leader>dO", function() require("dap").step_out() end, desc = "Step out" },
      { "<leader>dl", function() require("dap").run_last() end, desc = "Run last" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Toggle debug UI" },
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")
      dapui.setup()
      require("nvim-dap-virtual-text").setup()
      dap.listeners.after.event_initialized["dapui"] = function() dapui.open() end
      -- the UI stays open after the program ends so its output can be read; close with <leader>du

      -- .NET
      dap.adapters.coreclr = {
        type = "executable",
        command = "netcoredbg",
        args = { "--interpreter=vscode" },
      }
      -- nearest .csproj above the current file
      local function csproj()
        return vim.fs.find(function(n) return n:match("%.csproj$") end, {
          upward = true,
          path = vim.fn.expand("%:p:h"),
        })[1]
      end
      dap.configurations.cs = {
        {
          type = "coreclr",
          name = "Build & launch project",
          request = "launch",
          program = function()
            local proj = csproj()
            if not proj then
              vim.notify("No .csproj found above this file", vim.log.levels.ERROR)
              return dap.ABORT
            end
            vim.notify("dotnet build...")
            local r = vim.system({ "dotnet", "build", "-c", "Debug", proj }, { text = true }):wait()
            if r.code ~= 0 then
              vim.notify((r.stdout or "") .. (r.stderr or ""), vim.log.levels.ERROR)
              return dap.ABORT
            end
            local name = vim.fn.fnamemodify(proj, ":t:r")
            local dlls = vim.fn.glob(vim.fs.dirname(proj) .. "/bin/Debug/*/" .. name .. ".dll", false, true)
            if #dlls == 1 then
              return dlls[1]
            end
            return vim.fn.input("Path to dll: ", vim.fs.dirname(proj) .. "/bin/Debug/", "file")
          end,
          cwd = function()
            return vim.fs.dirname(csproj() or vim.fn.getcwd() .. "/x")
          end,
          env = {
            ASPNETCORE_ENVIRONMENT = "Development",
            ASPNETCORE_URLS = "http://localhost:5000",
          },
        },
        {
          type = "coreclr",
          name = "Attach to process",
          request = "attach",
          processId = require("dap.utils").pick_process,
        },
      }

      -- JS/TS (Node)
      dap.adapters["pwa-node"] = {
        type = "server",
        host = "localhost",
        port = "${port}",
        executable = { command = "js-debug", args = { "${port}" } },
      }
      for _, ft in ipairs({ "javascript", "typescript" }) do
        dap.configurations[ft] = {
          {
            type = "pwa-node",
            request = "launch",
            name = "Launch file",
            program = "${file}",
            cwd = "${workspaceFolder}",
            console = "integratedTerminal",
          },
          {
            type = "pwa-node",
            request = "launch",
            name = "Launch file (stop on first line)",
            program = "${file}",
            cwd = "${workspaceFolder}",
            console = "integratedTerminal",
            stopOnEntry = true,
          },
          {
            type = "pwa-node",
            request = "attach",
            name = "Attach to process",
            processId = require("dap.utils").pick_process,
            cwd = "${workspaceFolder}",
          },
        }
      end

      -- Godot: start the game from the editor first (Editor Settings > Network > Debug Adapter)
      dap.adapters.godot = { type = "server", host = "127.0.0.1", port = 6006 }
      dap.configurations.gdscript = {
        { type = "godot", request = "launch", name = "Launch scene", project = "${workspaceFolder}" },
      }
    end,
  },
}

