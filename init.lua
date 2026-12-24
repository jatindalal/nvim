----------
-- options
----------
vim.g.mapleader = " "
vim.g.clipboard = "osc52"
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.scrolloff = 4
vim.o.list = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.smarttab = true
vim.o.softtabstop = 0
vim.o.expandtab = true
vim.o.wrap = false
vim.o.splitbelow = true
vim.o.splitright = true
vim.o.synmaxcol = 240
vim.o.updatetime = 200
vim.o.redrawtime = 10000
vim.o.maxmempattern = 20000
vim.o.termguicolors = true
vim.opt.listchars = {
	tab = "▸ ",
	trail = "·",
	extends = "❯",
	precedes = "❮",
	nbsp = "␣",
}
vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.lsp.foldexpr()"
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
vim.o.exrc = true
vim.o.secure = true
vim.o.swapfile = false
vim.opt.undodir = vim.fn.expand("~/.cache/nvim/undodir")
vim.opt.guicursor =
	"n-v-c:block,i-ci-ve:ver25,r-cr:hor20,o:hor50,a:blinkwait700-blinkoff400-blinkon250-Cursor/lCursor,sm:block-blinkwait175-blinkoff150-blinkon175"
vim.opt.fillchars:append({ eob = " " })
vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true

-- keymaps
vim.keymap.set({ "t" }, "<Esc>", "<C-\\><C-n>")
vim.keymap.set({ "t", "i" }, "<C-h>", "<C-\\><C-n><C-w>h")
vim.keymap.set({ "t", "i" }, "<C-j>", "<C-\\><C-n><C-w>j")
vim.keymap.set({ "t", "i" }, "<C-k>", "<C-\\><C-n><C-w>k")
vim.keymap.set({ "t", "i" }, "<C-l>", "<C-\\><C-n><C-w>l")
vim.keymap.set({ "n" }, "<C-h>", "<C-w>h")
vim.keymap.set({ "n" }, "<C-j>", "<C-w>j")
vim.keymap.set({ "n" }, "<C-k>", "<C-w>k")
vim.keymap.set({ "n" }, "<C-l>", "<C-w>l")
vim.keymap.set({ "n" }, "<leader>to", vim.cmd.tabnew)
vim.keymap.set({ "n" }, "<S-l>", vim.cmd.tabnext)
vim.keymap.set({ "n" }, "<S-h>", vim.cmd.tabprev)
vim.keymap.set({ "n" }, "ss", vim.cmd.split)
vim.keymap.set({ "n" }, "sv", vim.cmd.vsplit)
vim.keymap.set({ "v" }, ">", ">gv")
vim.keymap.set({ "v" }, "<", "<gv")
vim.keymap.set({ "i" }, "<C-c>", "<Esc>")
vim.keymap.set({ "n" }, "<A-h>", ":vertical resize +5<Return>")
vim.keymap.set({ "n" }, "<A-l>", ":vertical resize -5<Return>")
vim.keymap.set({ "n" }, "<A-k>", ":horizontal resize +5<Return>")
vim.keymap.set({ "n" }, "<A-j>", ":horizontal resize -5<Return>")
vim.keymap.set({ "n", "v" }, "<leader>y", '"+y')
vim.keymap.set({ "n", "v" }, "<leader>p", '"+p')
vim.keymap.set({ "n" }, "x", '"_x', opts)
vim.keymap.set("n", "<leader>lg", function()
	vim.cmd.tabnew()
	vim.cmd("terminal lazygit")
	local buf = vim.api.nvim_get_current_buf()
	vim.api.nvim_create_autocmd("TermClose", {
		buffer = buf,
		once = true,
		callback = function()
			vim.schedule(function()
				if vim.api.nvim_buf_is_valid(buf) then
					vim.api.nvim_buf_delete(buf, { force = true })
				end
			end)
		end,
	})
	vim.cmd.startinsert()
end, { desc = "Open lazygit" })
vim.keymap.set("t", "<Esc>", function()
	local name = vim.api.nvim_buf_get_name(0)
	if name:match("lazygit") then
		return "<Esc>"
	end
	return "<C-\\><C-N>"
end, { expr = true })
vim.keymap.set({ "n", "v" }, "<leader>", "<nop>")
vim.keymap.set(
	"n",
	"<leader>s",
	[[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]],
	{ silent = false, desc = "Search and replace word under cursor" }
)
vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, {
	desc = "Diagnostics to location list",
})
vim.keymap.set({ "n" }, "<leader>e", function()
	if vim.bo.filetype == "netrw" then
		local prev = vim.fn.bufnr("#")

		if prev ~= -1 and vim.api.nvim_buf_is_valid(prev) and vim.bo[prev].filetype ~= "netrw" then
			vim.cmd.buffer(prev)
		else
			vim.cmd.enew()
		end
	else
		vim.cmd.Explore()
	end
end)

-----------
-- autocmds
-----------
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	callback = function()
		vim.hl.on_yank()
	end,
})
vim.api.nvim_create_autocmd("VimResized", {
	callback = function()
		local current_tab = vim.fn.tabpagenr()
		vim.cmd("tabdo wincmd =")
		vim.cmd("tabnext " .. current_tab)
	end,
})
vim.api.nvim_create_autocmd("BufReadPost", {
	callback = function(args)
		local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
		local line_count = vim.api.nvim_buf_line_count(args.buf)
		if mark[1] > 0 and mark[1] <= line_count then
			vim.api.nvim_win_set_cursor(0, mark)
			vim.schedule(function()
				vim.cmd("normal! zz")
			end)
		end
	end,
})
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("no_auto_comment", {}),
	callback = function()
		vim.opt_local.formatoptions:remove({ "c", "r", "o" })
	end,
})
vim.api.nvim_create_autocmd("BufRead", {
	group = vim.api.nvim_create_augroup("dotenv_ft", { clear = true }),
	pattern = { ".env", ".env.*" },
	callback = function()
		vim.bo.filetype = "dosini"
	end,
})

local function find_files(pattern)
	local files = vim.fn.systemlist({
		"fd",
		"--type",
		"f",
		"--hidden",
	})

	if vim.v.shell_error ~= 0 then
		return {}
	end

	return vim.fn.matchfuzzy(files, pattern)
end
vim.api.nvim_create_user_command("Find", function(opts)
	local function run(pattern)
		if not pattern or pattern == "" then
			return
		end

		local files = find_files(pattern)

		vim.fn.setqflist({}, " ", {
			title = "Find: " .. pattern,
			items = vim.tbl_map(function(file)
				return { filename = file }
			end, files),
		})

		vim.cmd("copen")
	end

	if opts.args ~= "" then
		run(opts.args)
	else
		vim.ui.input({ prompt = "Find: " }, run)
	end
end, {
	nargs = "?",
})

vim.opt.grepprg = "rg --vimgrep --smart-case --hidden"
vim.opt.grepformat = "%f:%l:%c:%m"
vim.api.nvim_create_user_command("Grep", function(opts)
	local pattern = opts.args

	if pattern == "" then
		vim.ui.input({ prompt = "Grep: " }, function(input)
			if input and input ~= "" then
				vim.cmd("silent grep! " .. vim.fn.fnameescape(input))
				vim.cmd("copen")
			end
		end)
	else
		vim.cmd("silent grep! " .. vim.fn.fnameescape(pattern))
		vim.cmd("copen")
	end
end, {
	nargs = "?",
})

vim.api.nvim_create_user_command("YankRelativePath", function(opts)
	local path = vim.fn.expand("%:.") .. "#L" .. vim.fn.line(".")
	vim.fn.setreg("+", path)
	vim.notify("Yanked: " .. path, vim.log.levels.INFO)
end, {
	nargs = 0,
})
vim.api.nvim_create_user_command("YankPath", function(opts)
	local path = vim.fn.expand("%:p") .. "#L" .. vim.fn.line(".")
	vim.fn.setreg("+", path)
	vim.notify("Yanked: " .. path, vim.log.levels.INFO)
end, {
	nargs = 0,
})

----------
-- plugins
----------
local function gh(repo)
	return "https://github.com/" .. repo
end

vim.pack.add({
	gh("rebelot/kanagawa.nvim"),
	gh("windwp/nvim-autopairs"),
	gh("tpope/vim-fugitive"),
	gh("karb94/neoscroll.nvim"),
	gh("saghen/blink.indent"),
	gh("folke/flash.nvim"),
	gh("esmuellert/codediff.nvim"),
	gh("stevearc/oil.nvim"),
	gh("nvim-treesitter/nvim-treesitter"),
	gh("MeanderingProgrammer/render-markdown.nvim"),
	{ src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
	gh("nvim-telescope/telescope.nvim"),
	gh("nvim-lua/plenary.nvim"),
	gh("nvim-telescope/telescope-ui-select.nvim"),
	gh("stevearc/conform.nvim"),
	gh("neovim/nvim-lspconfig"),
	gh("mason-org/mason.nvim"),
    gh("mfussenegger/nvim-dap"),
})
require("kanagawa").setup({
	commentStyle = { italic = false },
	keywordStyle = { italic = false },
	statementStyle = { bold = false },
	transparent = true,
})
vim.cmd.colorscheme("kanagawa")

require("nvim-autopairs").setup({})

require("neoscroll").setup({
	mappings = { "<C-u>", "<C-d>", "<C-b>", "<C-f>", "<C-y>", "<C-e>", "zt", "zz", "zb" },
	easing = "quadratic",
	duration_multiplier = 1.2,
})

require("blink.indent").setup({
	static = { char = "¦" },
	scope = { char = "¦" },
})

require("flash").toggle()
vim.keymap.set({ "n", "x", "o" }, "s", function()
	require("flash").jump()
end)

require("codediff").setup({
	explorer = {
		width = 50,
		auto_open_on_cursor = true,
		view_mode = "tree",
		line_stats = { enabled = true },
	},
	diff = {
		compact = true,
		compact_context_lines = 8,
		compact_sync_folds = true,
	},
	keymaps = {
		view = {},
	},
})

require("oil").setup({
	columns = {
		"icon",
		{ "permissions", highlight = "Type" },
		{ "size", highlight = "String" },
		{ "mtime", highlight = "Keyword" },
	},
	keymaps = {
		["h"] = { "actions.parent", mode = "n" },
		["q"] = { "actions.close", mode = "n" },
	},
	view_options = {
		show_hidden = true,
	},
	float = {
		border = "rounded",
		win_options = {
			winblend = 0,
		},
		max_width = 200,
	},
})
vim.keymap.set("n", "<leader>e", function()
	if vim.bo.filetype == "oil" then
		require("oil").close()
	else
		require("oil").open()
	end
end, { desc = "File navigation" })

require("nvim-treesitter").install({
	"c",
	"cpp",
	"python",
	"rust",
	"dockerfile",
	"json",
	"yaml",
	"cmake",
	"lua",
	"markdown",
	"markdown_inline",
})

require("render-markdown").setup({})

require("blink.cmp").setup({
	keymap = {
		preset = "enter",
		["<C-space>"] = {
			function(cmp)
				cmp.show()
			end,
		},
	},
	completion = {
		menu = {
			border = "rounded",
			auto_show = false,
			draw = {
				columns = { { "label", "label_description", gap = 0 } },
			},
		},
	},
	sources = { default = { "lsp", "path" } },
	snippets = { preset = "default" },
	fuzzy = { implementation = "lua" },
	signature = { enabled = false },
})
local hl = vim.api.nvim_set_hl
hl(0, "BlinkCmpMenu", { bg = "none" })
hl(0, "BlinkCmpMenuSelection", { bg = "#ccccaa", fg = "#010101" })
hl(0, "BlinkCmpMenuBorder", { fg = "#ccccaa", bg = "none" })
hl(0, "BlinkCmpScrollBarThumb", { fg = "#ccccaa", bg = "#ccccaa" })
hl(0, "BlinkCmpDoc", { bg = "none" })
hl(0, "BlinkCmpDocBorder", { bg = "none", fg = "#ccccaa" })
hl(0, "BlinkCmpDocSeparator", { bg = "none", fg = "#ccccaa" })
hl(0, "BlinkCmpSignatureHelp", { bg = "none" })
hl(0, "BlinkCmpSignatureHelpBorder", { bg = "none", fg = "#ccccaa" })
hl(0, "Normal", { bg = "none" })

require("telescope").setup({
	pickers = {
		find_files = {
			file_ignore_patterns = { "node_modules", ".git", ".venv", "build" },
			hidden = true,
			previewer = false,
			theme = "ivy",
		},
		live_grep = {
			previewer = false,
			file_ignore_patterns = { "node_modules", ".git", ".venv" },
			additional_args = function(_)
				return { "--hidden" }
			end,
			theme = "ivy",
		},
		buffers = {
			previewer = false,
		},
		current_buffer_fuzzy_find = {
			previewer = false,
		},
	},
})
pcall(require("telescope").load_extension, "fzf")
pcall(require("telescope").load_extension, "ui-select")
local builtin = require("telescope.builtin")
vim.keymap.set("n", ";f", function()
	builtin.find_files()
end)
vim.keymap.set("n", ";r", function()
	builtin.live_grep()
end)
vim.keymap.set("n", ";l", function()
	builtin.current_buffer_fuzzy_find()
end)
vim.keymap.set("n", ";b", function()
	builtin.buffers()
end)
vim.keymap.set("n", ";c", function()
	vim.cmd("e " .. vim.fn.stdpath("config") .. "/init.lua")
end)
local conform = require("conform")
conform.setup({
	notify_on_error = true,
	formatters_by_ft = {
		lua = { "stylua" },
		sh = { "shfmt" },
		python = { "black", "ruff_format" },
		json = { "prettier", "jq" },
		cpp = { "clang_format" },
		c = { "clang_format" },
		rust = { "rustfmt" },
	},
	formatters = {
		clang_format = {
			args = {
				"--style={BasedOnStyle: WebKit, IndentWidth: 4, TabWidth: 4, UseTab: Always, AccessModifierOffset: -4, Cpp11BracedListStyle: false, ReferenceAlignment: Right, PointerAlignment: Right}",
			},
		},
	},
})
vim.keymap.set({ "n", "v" }, "<leader>f", function()
	conform.format({ async = true, lsp_format = "fallback" })
end)

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
	callback = function(event)
		local map = function(keys, func, desc, mode)
			mode = mode or "n"
			vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
		end
		map("grn", vim.lsp.buf.rename, "[R]e[n]ame")
		map("gra", vim.lsp.buf.code_action, "[G]oto Code [A]ction", { "n", "x" })
		map("grD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
		map("grd", builtin.lsp_definitions, "[G]oto [D]efinition")
		map("gri", builtin.lsp_implementations, "[G]oto [I]mplementation")
		map("grt", builtin.lsp_type_definitions, "[G]oto [T]ype Definition")
		map("gW", builtin.lsp_dynamic_workspace_symbols, "Open Workspace Symbols")
		map("gO", builtin.lsp_document_symbols, "Open Document Symbols")
		map("K", vim.lsp.buf.hover, "Hover")
		map("gK", vim.lsp.buf.signature_help, "Signature Help")

		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if client and client:supports_method("textDocument/inlayHint", event.buf) then
			map("<leader>th", function()
				vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
			end, "[T]oggle Inlay [H]ints")
			-- client.server_capabilities.semanticTokensProvider = nil
		end
	end,
})
vim.diagnostic.config({
	float = { border = "single", source = "if_many" },
	underline = false,
	signs = false,
})
local servers = {
	clangd = {},
	dockerls = {},
	jsonls = {},
	yamlls = {},
	basedpyright = {},
	rust_analyzer = {},
	neocmake = {},
	lua_ls = {},
}
for name, server in pairs(servers) do
	vim.lsp.config(name, server)
	vim.lsp.enable(name)
end

require("mason").setup()


local uname = vim.uv.os_uname().sysname
local OS = {
	windows = uname == "Windows_NT",
	mac = uname == "Darwin",
	linux = uname == "Linux",
	wsl = vim.fn.has("wsl") == 1,
}
local is_win = OS.windows
local is_mac = OS.mac
local is_linux = OS.linux
local exe = is_win and ".exe" or ""

local dap = require("dap")
local mason_root = vim.fs.joinpath(vim.fn.stdpath("data"), "mason")

local function adapter_bin(pkg, rel)
	local dir = vim.fs.joinpath(mason_root, "packages", pkg)
	if vim.uv.fs_stat(dir) == nil then
		return nil
	end
	local path = vim.fs.joinpath(dir, rel) .. exe
	return vim.fn.executable(path) == 1 and path or nil
end

local codelldb_path = adapter_bin("codelldb", "extension/adapter/codelldb") or vim.fn.exepath("codelldb")
local cpptools_path = adapter_bin("cpptools", "extension/debugAdapters/bin/OpenDebugAD7")
	or vim.fn.exepath("OpenDebugAD7")


dap.adapters.codelldb = codelldb_path and {
	type = "server",
	port = "${port}",
	executable = {
		command = codelldb_path,
		args = { "--port", "${port}" },
	},
} or nil

dap.adapters.cppdbg = cpptools_path and {
	id = "cppdbg",
	type = "executable",
	command = cpptools_path,
} or nil

local mi_mode = is_mac and "lldb" or "gdb"
local mi_debugger = vim.fn.exepath(mi_mode)
if mi_debugger == "" then
	mi_debugger = is_mac and "/usr/bin/lldb" or "gdb"
end

local function pick_program()
	return vim.fn.input("Path to executable: " .. vim.fn.getcwd() .. "/", "", "file")
end

local function pick_pid()
	return require("dap.utils").pick_process()
end

local codelldb_configs = {
	{
		name = "codelldb: launch",
		type = "codelldb",
		request = "launch",
		program = pick_program,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
		args = {},
	},
	{
		name = "codelldb: attach",
		type = "codelldb",
		request = "attach",
		pid = pick_pid,
		cwd = "${workspaceFolder}",
	},
}

local cppdbg_configs = {
	{
		name = "cppdbg: launch",
		type = "cppdbg",
		request = "launch",
		program = pick_program,
		args = {},
		cwd = "${workspaceFolder}",
		stopAtEntry = false,
		externalConsole = false,
		MIMode = mi_mode,
		miDebuggerPath = mi_debugger,
		setupCommands = mi_mode == "gdb" and {
			{ description = "pretty printing", text = "-enable-pretty-printing", ignoreFailures = true },
		} or nil,
	},
	{
		name = "cppdbg: attach",
		type = "cppdbg",
		request = "attach",
		program = pick_program,
		MIMode = mi_mode,
		miDebuggerPath = mi_debugger,
	},
}

for _, ft in ipairs({ "c", "cpp", "objc", "objcpp" }) do
	dap.configurations[ft] = vim.list_extend(vim.deepcopy(codelldb_configs), vim.deepcopy(cppdbg_configs))
end
for _, ft in ipairs({ "rust", "zig" }) do
	dap.configurations[ft] = vim.deepcopy(codelldb_configs)
end
