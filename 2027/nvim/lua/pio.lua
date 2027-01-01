-- PlatformIO: ESP32, ESP8266/NodeMCU, Arduino and everything else `pio` supports.
--   <leader>pb build    <leader>pu upload + monitor    <leader>pm serial monitor
--   <leader>pc refresh completion (after changing platformio.ini or libraries)
--   :Pio <args> runs any other pio command, e.g. :Pio run -t clean
local function root()
	return vim.fs.root(0, "platformio.ini")
end

local function pio(args)
	if vim.fn.executable("pio") == 0 then
		return vim.notify("PlatformIO is not installed (command `pio`)", vim.log.levels.ERROR)
	end
	local cwd = root() or vim.fn.getcwd()
	vim.cmd("silent! wall")
	vim.cmd("botright 15new")
	vim.fn.jobstart(vim.list_extend({ "pio" }, args), { term = true, cwd = cwd })
	vim.cmd.startinsert()
end

-- clangd learns include paths and board defines from compile_commands.json
local function compiledb()
	local cwd = root()
	if not cwd then
		return vim.notify("No platformio.ini found", vim.log.levels.WARN)
	end
	if vim.fn.executable("pio") == 0 then
		return vim.notify("PlatformIO is not installed (command `pio`)", vim.log.levels.ERROR)
	end
	-- without this clangd mixes the PC's /usr/include into ESP32 code
	if not vim.uv.fs_stat(cwd .. "/.clangd") then
		vim.fn.writefile({ "CompileFlags:", "  Add: [-nostdlibinc]" }, cwd .. "/.clangd")
	end
	vim.notify("PlatformIO: preparing completion (the first run downloads the toolchain)...")
	vim.system({ "pio", "run", "-t", "compiledb" }, { cwd = cwd, text = true }, vim.schedule_wrap(function(result)
		if result.code ~= 0 then
			return vim.notify(result.stderr ~= "" and result.stderr or result.stdout, vim.log.levels.ERROR)
		end
		if #vim.lsp.get_clients({ name = "clangd" }) > 0 then
			vim.cmd("silent! lsp restart clangd")
		end
		vim.notify("PlatformIO: completion ready")
	end))
end

local function map(lhs, rhs, desc)
	vim.keymap.set("n", lhs, rhs, { desc = "PlatformIO: " .. desc })
end

-- stylua: ignore start
map("<leader>pb", function() pio({ "run" }) end, "build")
map("<leader>pu", function() pio({ "run", "-t", "upload", "-t", "monitor" }) end, "upload and monitor")
map("<leader>pm", function() pio({ "device", "monitor" }) end, "serial monitor")
map("<leader>pc", compiledb, "refresh completion")
-- stylua: ignore end

vim.api.nvim_create_user_command("Pio", function(opts)
	pio(opts.fargs)
end, { nargs = "+", complete = "file", desc = "Run a PlatformIO command" })

-- Only a hint: `pio` runs the project's extra_scripts, so never start it for
-- a repository that was merely opened.
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("mike-pio", { clear = true }),
	pattern = { "c", "cpp", "arduino" },
	callback = function()
		local cwd = root()
		if cwd and not vim.uv.fs_stat(cwd .. "/compile_commands.json") then
			vim.schedule(function()
				vim.notify_once("PlatformIO project: press <leader>pc once to enable completion")
			end)
		end
	end,
})
