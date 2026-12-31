-- Fall back to the toolchain's own bin directory when it isn't on PATH
local blood = vim.fn.executable("blood") == 1 and "blood" or vim.fs.normalize("~/.blood/bin/blood")

return {
  cmd = { blood, "lsp" },
  filetypes = { "blood" },
  root_dir = function(bufnr, on_dir)
    local name = vim.api.nvim_buf_get_name(bufnr)
    local root = vim.fs.root(name, "workspace.blood")
        or vim.fs.root(name, "package.blood")
        or vim.fs.root(name, ".git")

    if root then
      on_dir(root)
    end
  end,
}
