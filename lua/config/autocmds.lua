-- Trim trailing whitespace on save
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*",
  callback = function()
    -- Save current cursor position
    local save_cursor = vim.fn.getpos(".")
    -- Remove trailing whitespace
    vim.cmd([[%s/\s\+$//e]])
    -- Restore cursor position
    vim.fn.setpos(".", save_cursor)
  end,
})

-- Clear search highlights when entering insert mode
vim.api.nvim_create_autocmd("InsertEnter", {
  pattern = "*",
  callback = function()
    vim.cmd("nohlsearch")
  end,
})

-- Close the snacks explorer sidebar on :q so it never traps you with an empty buffer
vim.api.nvim_create_autocmd("QuitPre", {
  callback = function()
    local explorer_wins, other = {}, 0
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      -- skip floating windows (notifier popups, etc.) so they don't count as a real window
      if vim.api.nvim_win_get_config(win).relative == "" then
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.bo[buf].filetype == "snacks_picker_list" then
          explorer_wins[#explorer_wins + 1] = win
        else
          other = other + 1
        end
      end
    end
    -- only the window being quit is left besides the explorer -> close it too
    if other == 1 then
      for _, win in ipairs(explorer_wins) do
        pcall(vim.api.nvim_win_close, win, true)
      end
    end
  end,
})
