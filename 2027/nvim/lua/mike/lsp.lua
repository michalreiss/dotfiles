local capabilities = require("blink.cmp").get_lsp_capabilities()

vim.lsp.config("*", {
	capabilities = capabilities,
})

vim.lsp.enable({
	"lua",
	"go",
	"bashls",
	"clangd",
	"sqls",
})

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("mike-lsp-attach", {
		clear = true,
	}),

	callback = function(event)
		local bufnr = event.buf

		-- local function map(lhs, rhs, desc)
		-- 	vim.keymap.set("n", lhs, rhs, {
		-- 		buffer = bufnr,
		-- 		desc = desc,
		-- 	})
		-- end

		-- map("K", vim.lsp.buf.hover, "LSP Hover")
		local client = vim.lsp.get_client_by_id(event.data.client_id)

		if client and client:supports_method("textDocument/inlayHint") then
			vim.lsp.inlay_hint.enable(true, {
				bufnr = bufnr,
			})
		end
	end,
})
