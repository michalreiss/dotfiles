local pio = vim.env.PLATFORMIO_CORE_DIR or vim.fs.normalize("~/.platformio")

return {
	cmd = {
		"clangd",
		"--background-index",
		"--clang-tidy",
		-- let clangd ask these compilers for their system headers and target
		"--query-driver=" .. table.concat({
			pio .. "/packages/*/bin/*",
			vim.fs.normalize("~/.espressif/tools/**/bin/*"),
			vim.fs.normalize("~/.arduino15/packages/**/bin/*"),
		}, ","),
	},
	filetypes = { "c", "cpp", "objc", "objcpp", "arduino" },
	get_language_id = function(_, filetype)
		return filetype == "arduino" and "cpp" or filetype
	end,
	root_markers = {
		"platformio.ini",
		"compile_commands.json",
		"compile_flags.txt",
		".clangd",
		".git",
	},
}
