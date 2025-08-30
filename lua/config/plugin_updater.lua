-- plugin_updater.lua - Atualizador de plugins para Neovim 0.12

local M = {}

-- Diretório dos plugins
local PLUGIN_DIR = vim.fn.stdpath("data") .. "/site/pack/core/opt"

-- Função para executar comando shell e capturar output
local function run_command(cmd, cwd)
  local handle = io.popen("cd " .. cwd .. " && " .. cmd .. " 2>&1")
  local result = handle:read("*a")
  local success = handle:close()
  return success, result:gsub("\n$", "")
end

-- Função para verificar se é um repositório git
local function is_git_repo(path)
  return vim.fn.isdirectory(path .. "/.git") == 1
end

-- Função para atualizar um plugin específico
local function update_plugin(plugin_name)
  local plugin_path = PLUGIN_DIR .. "/" .. plugin_name

  if vim.fn.isdirectory(plugin_path) == 0 then
    vim.notify("Plugin not found: " .. plugin_name, vim.log.levels.WARN)
    return false
  end

  if not is_git_repo(plugin_path) then
    vim.notify("Plugin " .. plugin_name .. " is not a git repository", vim.log.levels.WARN)
    return false
  end

  vim.notify("🔄 Updating " .. plugin_name .. "...", vim.log.levels.INFO)

  -- Obter hash atual
  local success, old_hash = run_command("git rev-parse HEAD", plugin_path)
  if not success then
    vim.notify("❌ Failed while getting hash of " .. plugin_name, vim.log.levels.ERROR)
    return false
  end

  -- Atualizar
  success = run_command("git pull --quiet", plugin_path)
  if not success then
    vim.notify("❌ Failed while updating " .. plugin_name, vim.log.levels.ERROR)
    return false
  end

  -- Verificar se houve mudanças
  success, new_hash = run_command("git rev-parse HEAD", plugin_path)
  if not success then
    vim.notify("❌ Failed while verifying update of " .. plugin_name, vim.log.levels.ERROR)
    return false
  end

  if old_hash == new_hash then
    vim.notify("✅ " .. plugin_name .. " is already up-to-date", vim.log.levels.INFO)
    return true
  end

  vim.notify("✅ " .. plugin_name .. " successfully updated", vim.log.levels.INFO)

  -- Compilações específicas
  if plugin_name == "blink.cmp" then
    if vim.fn.executable("cargo") == 1 then
      vim.notify("🔨 Compiling blink.cmp...", vim.log.levels.INFO)
      local compile_success = run_command("cargo build --release --quiet", plugin_path)
      if compile_success then
        vim.notify("✅ blink.cmp compiled", vim.log.levels.INFO)
      else
        vim.notify("❌ Failed while compiling blink.cmp", vim.log.levels.WARN)
      end
    end
  elseif plugin_name == "LuaSnip" then
    if vim.fn.executable("make") == 1 then
      vim.notify("🔨 Compiling LuaSnip...", vim.log.levels.INFO)
      local compile_success = run_command("make install_jsregexp", plugin_path)
      if compile_success then
        vim.notify("✅ LuaSnip compilied", vim.log.levels.INFO)
      else
        vim.notify("❌ Failed while compiling LuaSnip", vim.log.levels.WARN)
      end
    end
  end

  return true
end

-- Função para atualizar todos os plugins
function M.update_all()
  vim.notify("🔄 Beginning update of all plugins...", vim.log.levels.INFO)

  local updated_count = 0
  local error_count = 0

  -- Listar todos os diretórios de plugins
  local plugins = vim.fn.readdir(PLUGIN_DIR)

  for _, plugin_name in ipairs(plugins) do
    local plugin_path = PLUGIN_DIR .. "/" .. plugin_name
    if vim.fn.isdirectory(plugin_path) == 1 then
      if update_plugin(plugin_name) then
        updated_count = updated_count + 1
      else
        error_count = error_count + 1
      end
    end
  end

  -- Resumo
  vim.notify(string.format("📊 Summary: %d updated, %d errors", updated_count, error_count), vim.log.levels.INFO)

  if updated_count > 0 then
    vim.notify("💡 Restart Neovim to apply updates", vim.log.levels.WARN)
  end
end

-- Função para atualizar plugin específico
function M.update_plugin(plugin_name)
  update_plugin(plugin_name)
end

-- Função para listar plugins instalados
function M.list_plugins()
  local plugins = vim.fn.readdir(PLUGIN_DIR)
  vim.notify("📦 Installed plugins listed in messages", vim.log.levels.INFO)
  for _, plugin_name in ipairs(plugins) do
    local plugin_path = PLUGIN_DIR .. "/" .. plugin_name
    if vim.fn.isdirectory(plugin_path) == 1 then
      print("  • " .. plugin_name)
    end
  end
end

-- Criar comandos de usuário
vim.api.nvim_create_user_command("PluginUpdateAll", M.update_all, { desc = "Update all plugins" })
vim.api.nvim_create_user_command("PluginUpdate", function(opts)
  if opts.args and opts.args ~= "" then
    M.update_plugin(opts.args)
  else
    vim.notify("Usage: :PluginUpdate <plugin_name>", vim.log.levels.ERROR)
  end
end, {
  nargs = 1,
  complete = function()
    return vim.fn.readdir(PLUGIN_DIR)
  end,
  desc = "Update specific plugin",
})
vim.api.nvim_create_user_command("PluginList", M.list_plugins, { desc = "Lists installed plugins" })

return M
