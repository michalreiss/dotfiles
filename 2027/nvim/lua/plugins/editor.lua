return {
	{
		"folke/tokyonight.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("tokyonight").setup({ transparent = true })
			vim.cmd.colorscheme("tokyonight")
		end,
	},
	{
		"echasnovski/mini.nvim",
		config = function()
			local statusline = require("mini.statusline")
			statusline.setup({ use_icons = vim.g.have_nerd_font })
			statusline.section_location = function()
				return "%2l:%-2v"
			end
			require("mini.pairs").setup()
		end,
	},
	{
		"stevearc/oil.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("oil").setup({
				view_options = { show_hidden = true },
				keymaps = { ["<C-p>"] = false },
			})
			vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })
		end,
	},
	{
		"nvim-telescope/telescope.nvim",
		branch = "master",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		},
		config = function()
			local telescope = require("telescope")
			telescope.setup({})
			pcall(telescope.load_extension, "fzf")

			local builtin = require("telescope.builtin")
			local map = vim.keymap.set
			map("n", "<C-p>", function()
				-- outside a git repository git_files only prints an error
				local find = vim.fs.root(0, ".git") and builtin.git_files or builtin.find_files
				find()
			end, { desc = "Find files" })
			map("n", "<C-f>", builtin.current_buffer_fuzzy_find, { desc = "Search in current file" })
			map("n", "<leader>f", builtin.live_grep, { desc = "Search in working directory" })
			map("n", "<leader>sh", builtin.help_tags, { desc = "Search Help" })
			map("n", "<leader>sk", builtin.keymaps, { desc = "Search Keymaps" })
			map("n", "<leader><leader>", builtin.buffers, { desc = "[ ] Find existing buffers" })
			map("n", "<leader>d", builtin.diagnostics, { desc = "Open diagnostic Quickfix list" })
			map("n", "<leader>sn", function()
				builtin.find_files({ cwd = vim.fn.stdpath("config") })
			end, { desc = "Search Neovim files" })
		end,
	},
	{
		"ThePrimeagen/harpoon",
		branch = "harpoon2",
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			local harpoon = require("harpoon")
			harpoon:setup()

			vim.keymap.set("n", "<C-e>", function()
				harpoon.ui:toggle_quick_menu(harpoon:list())
			end, { desc = "Harpoon menu" })
			vim.keymap.set("n", "<leader>a", function()
				harpoon:list():add()
			end, { desc = "Harpoon add file" })
			for i, key in ipairs({ "<C-h>", "<C-t>", "<C-n>", "<C-s>" }) do
				vim.keymap.set("n", key, function()
					harpoon:list():select(i)
				end, { desc = "Harpoon file " .. i })
			end
		end,
	},
	{
		"tpope/vim-fugitive",
		config = function()
			vim.keymap.set("n", "<leader>gg", ":Git<CR>", { desc = "Git status" })
		end,
	},
	{
		"lewis6991/gitsigns.nvim",
		config = function()
			require("gitsigns").setup()
			vim.keymap.set("n", "<leader>gtb", ":Gitsigns toggle_current_line_blame<CR>", { desc = "Toggle line blame" })
			vim.keymap.set("n", "<leader>gb", ":Gitsigns blame<CR>", { desc = "Git blame" })
		end,
	},
}
