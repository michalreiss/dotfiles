local parsers = {
	"arduino",
	"bash",
	"c",
	"cpp",
	"go",
	"gomod",
	"gosum",
	"ini",
	"json",
	"lua",
	"luadoc",
	"markdown",
	"markdown_inline",
	"query",
	"sql",
	"toml",
	"vim",
	"vimdoc",
	"yaml",
}

return {
	{ "mason-org/mason.nvim", opts = {} },
	{
		"saghen/blink.cmp",
		version = "1.*", -- tagged releases ship a prebuilt binary, no Rust needed
		dependencies = { "rafamadriz/friendly-snippets" },
		opts = {
			keymap = { preset = "default" },
			completion = {
				menu = { border = "rounded" },
				documentation = {
					auto_show = true,
					auto_show_delay_ms = 500,
					window = { border = "rounded" },
				},
			},
			sources = { default = { "lsp", "path", "snippets", "buffer" } },
			fuzzy = { implementation = "prefer_rust_with_warning" },
		},
	},
	{
		"nvim-treesitter/nvim-treesitter",
		lazy = false,
		branch = "main",
		build = ":TSUpdate",
		config = function()
			local function install()
				if vim.fn.executable("tree-sitter") == 1 then
					require("nvim-treesitter").install(parsers)
				end
			end
			install()
			-- on a new machine lua/tools.lua has to fetch the tree-sitter CLI first
			vim.api.nvim_create_autocmd("User", { pattern = "ToolsInstalled", callback = install })

			vim.api.nvim_create_autocmd("FileType", {
				callback = function(args)
					local lang = vim.treesitter.language.get_lang(args.match)
					if not lang or not pcall(vim.treesitter.start, args.buf, lang) then
						return
					end
					if vim.treesitter.query.get(lang, "indents") then
						vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
					end
				end,
			})
		end,
	},
	{
		"rest-nvim/rest.nvim",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		ft = "http",
		config = function()
			vim.g.rest_nvim = {
				request = { skip_ssl_verification = false },
				response = { hooks = { format = true, decode_url = true } },
			}

			local parser = vim.fn.stdpath("data") .. "/lazy-rocks/rest.nvim/lib/lua/5.1/parser/http.so"
			if vim.uv.fs_stat(parser) then
				pcall(vim.treesitter.language.add, "http", { path = parser })
			end

			local function setup(buf)
				pcall(vim.treesitter.start, buf, "http")
				vim.keymap.set("n", "<leader>rr", "<cmd>Rest run<cr>", { buffer = buf, desc = "Run HTTP request" })
				vim.keymap.set("n", "<leader>rl", "<cmd>Rest last<cr>", { buffer = buf, desc = "Run last HTTP request" })
			end
			vim.api.nvim_create_autocmd("FileType", {
				pattern = "http",
				callback = function(args)
					setup(args.buf)
				end,
			})
			if vim.bo.filetype == "http" then
				setup(0)
			end
		end,
	},
}
