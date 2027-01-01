-- Needs: neovim 0.12+, git, curl, unzip, a C compiler, make, ripgrep, a Nerd Font.
-- Optional: go (gopls, sqls), npm (bashls), luarocks + lua5.1 (rest.nvim),
-- platformio-core + platformio-core-udev (microcontrollers).
-- Everything else (plugins, LSP servers, parsers) installs itself on first start.

-- options
vim.g.have_nerd_font = true
vim.g.mapleader = " "
vim.opt.clipboard = "unnamedplus"
vim.opt.colorcolumn = "80"
vim.opt.ignorecase = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.smartcase = true
vim.opt.swapfile = false
vim.opt.tabstop = 4
vim.opt.textwidth = 80
vim.opt.undofile = true
vim.opt.winborder = "rounded"
vim.opt.wrap = false

-- keymaps (plugin keymaps live next to the plugins)
local map = vim.keymap.set

local function jump_diagnostic(count)
	return function()
		vim.diagnostic.jump({
			count = count,
			on_jump = function(_, bufnr)
				vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
			end,
		})
	end
end

map("n", "<leader>x", ":.lua<CR>", { desc = "Run line as Lua" })
map("v", "<leader>x", ":lua<CR>", { desc = "Run selection as Lua" })
map("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "[d", jump_diagnostic(-1), { desc = "Go to previous Diagnostic message" })
map("n", "]d", jump_diagnostic(1), { desc = "Go to next Diagnostic message" })
map("n", "<leader>w", ":bd<CR>", { desc = "Delete buffer" })
map("n", "<leader>W", ":bd!<CR>", { desc = "Delete buffer no matter what" })

-- plugins
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"--branch=stable",
		"https://github.com/folke/lazy.nvim.git",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)
require("lazy").setup("plugins", { change_detection = { notify = false } })

-- autocommands
local group = vim.api.nvim_create_augroup("mike", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
	group = group,
	desc = "Highlight yanked text",
	callback = function()
		vim.hl.on_yank()
	end,
})

vim.api.nvim_create_autocmd("LspAttach", {
	group = group,
	desc = "Enable inlay hints",
	callback = function(event)
		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if client and client:supports_method("textDocument/inlayHint") then
			vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
		end
	end,
})

require("tools") -- LSP servers
require("pio") -- microcontrollers
