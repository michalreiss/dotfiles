-- Enables the servers from lsp/*.lua and installs the missing ones with Mason.
-- A binary already in PATH (e.g. from pacman) is used as is.
local tools = {
	{ bin = "tree-sitter", pkg = "tree-sitter-cli" },
	{ bin = "clangd", pkg = "clangd", lsp = "clangd" },
	{ bin = "lua-language-server", pkg = "lua-language-server", lsp = "lua" },
	{ bin = "gopls", pkg = "gopls", lsp = "go", needs = "go" },
	{ bin = "sqls", pkg = "sqls", lsp = "sqls", needs = "go" },
	{ bin = "bash-language-server", pkg = "bash-language-server", lsp = "bashls", needs = "npm" },
}

local function has(bin)
	return vim.fn.executable(bin) == 1
end

local function enable(tool)
	if tool.lsp then
		vim.lsp.enable(tool.lsp)
	end
end

local missing = {}
for _, tool in ipairs(tools) do
	if has(tool.bin) then
		enable(tool)
	elseif not tool.needs or has(tool.needs) then
		missing[#missing + 1] = tool
	end
end

if #missing == 0 then
	return
end

local registry = require("mason-registry")
registry.refresh(vim.schedule_wrap(function()
	for _, tool in ipairs(missing) do
		local ok, pkg = pcall(registry.get_package, tool.pkg)
		if ok and not pkg:is_installing() then
			vim.notify("Installing " .. tool.pkg)
			pkg:install({}, vim.schedule_wrap(function(success)
				if success then
					enable(tool) -- also attaches to buffers that are already open
					vim.api.nvim_exec_autocmds("User", { pattern = "ToolsInstalled" })
				else
					vim.notify("Could not install " .. tool.pkg .. ", see :Mason", vim.log.levels.WARN)
				end
			end))
		end
	end
end))
