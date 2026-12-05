return {
	cmd = { "gopls" },
	root_markers = { "go.work", "go.mod", ".git" },
	filetypes = { "go", "gomod", "gowork" },
	settings = {
		gopls = {
			analyses = {
				unusedparams = true,
			},
			staticcheck = true,
			gofumpt = true,
		},
	},
}
