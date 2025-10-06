local function get_python_path()
  -- Try to find a .venv in the project root
  local venv = vim.fn.glob(vim.fn.getcwd() .. "/.venv/bin/python")
  if vim.fn.executable(venv) == 1 then
    return venv
  end
  -- Fallback to system Python
  return "python3"
end

return {
  cmd = { vim.fn.stdpath("data") .. "/mason/bin/pyright-langserver", "--stdio" },
  root_markers = { ".venv", ".git", "pyproject.toml" },
  -- root_dir = require("lspconfig.util").root_pattern(".git", ".venv", "pyproject.toml"),
  filetypes = { "python" },
  settings = {
    python = {
      pythonPath = get_python_path(),
      analysis = {
        typeCheckingMode = "basic",
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
      },
    },
  },
}
