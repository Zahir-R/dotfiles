-- Godot's external editor setting sends files to a running nvim through this socket.
-- Godot > Editor Settings > Text Editor > External:
--   Exec Path: nvim
--   Exec Flags: --server ./godothost --remote-send "<C-\><C-N>:e {file}<CR>:call cursor({line}+1,{col})<CR>"
local group = vim.api.nvim_create_augroup("godot_server", { clear = true })

vim.api.nvim_create_autocmd("VimEnter", {
  group = group,
  callback = function()
    local sock = vim.fn.getcwd() .. "/godothost"
    if not vim.uv.fs_stat(vim.fn.getcwd() .. "/project.godot") then
      return
    end
    if vim.uv.fs_stat(sock) then
      -- another nvim already serves it: leave it alone; otherwise it's a stale file from a crash
      local ok, chan = pcall(vim.fn.sockconnect, "pipe", sock, { rpc = true })
      if ok and chan > 0 then
        vim.fn.chanclose(chan)
        return
      end
      vim.uv.fs_unlink(sock)
    end
    vim.g.godot_server = vim.fn.serverstart(sock)
  end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
  group = group,
  callback = function()
    if vim.g.godot_server then
      pcall(vim.fn.serverstop, vim.g.godot_server)
      pcall(vim.uv.fs_unlink, vim.g.godot_server)
    end
  end,
})
