-- General keymaps. Plugin-specific mappings live in their plugin spec
-- (`keys = { ... }`) under lua/plugins/.

-- Mouse: scrolling is the only thing it does. Every button press, drag and
-- release is a no-op, so clicks don't move the cursor, focus windows, open
-- the right-click menu, paste (middle click) or select text. Releases need
-- mapping too: a release away from the press point, or the release of a
-- double-click, starts Visual mode on its own.
for _, button in ipairs({ "Left", "Right", "Middle", "X1", "X2" }) do
  for _, mod in ipairs({ "", "2-", "3-", "4-", "S-", "C-", "A-", "D-" }) do
    for _, event in ipairs({ "Mouse", "Drag", "Release" }) do
      vim.keymap.set({ "n", "x", "s", "o", "i", "t" }, "<" .. mod .. button .. event .. ">", "<Nop>")
    end
  end
end

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- System clipboard yank and delete
vim.keymap.set({ "n", "x" }, "<leader>y", '"+y', { desc = "Copy to clipboard" })
vim.keymap.set({ "n", "x" }, "<leader>d", '"+d', { desc = "Delete to clipboard" })

-- Change directory to current file
vim.keymap.set("n", "<leader>cd", "<cmd>cd %:p:h<CR><cmd>pwd<CR>", { desc = "Change directory to current file" })

-- Accept LSP fixes (lintr via r_language_server, ruff). `gra` still opens the
-- full menu, including the "disable for this line" actions.
-- The servers only fix the diagnostics they're sent, and by default Neovim
-- sends just those under the cursor column, so pass them explicitly.
local function lsp_diagnostics(opts)
  local diags = {}
  for _, d in ipairs(vim.diagnostic.get(0, opts)) do
    diags[#diags + 1] = d.user_data and d.user_data.lsp or nil
  end
  return diags
end
vim.keymap.set("n", "<leader>ca", function()
  local line = vim.api.nvim_win_get_cursor(0)[1]
  vim.lsp.buf.code_action({
    apply = true, -- no menu when there's exactly one preferred fix
    context = { only = { "quickfix" }, diagnostics = lsp_diagnostics({ lnum = line - 1 }) },
    range = { start = { line, 0 }, ["end"] = { line, #vim.api.nvim_get_current_line() } },
    filter = function(a)
      return a.isPreferred
    end,
  })
end, { desc = "Apply fix on this line" })
vim.keymap.set("n", "<leader>cA", function()
  local diags = lsp_diagnostics()
  vim.lsp.buf.code_action({
    apply = true,
    context = { only = { "source.fixAll" }, diagnostics = diags },
    range = { start = { 1, 0 }, ["end"] = { vim.api.nvim_buf_line_count(0), 0 } },
  })
end, { desc = "Fix all auto-fixable problems" })
