-- Use Neovim's built-in treesitter (no nvim-treesitter plugin).
-- Parsers must exist on the runtimepath as `parser/<lang>.so`.
-- Nvim 0.12 bundles: c, lua, markdown, markdown_inline, query, vim, vimdoc.
-- For others, drop a `.so` into ~/.config/nvim/parser/ (built via tree-sitter CLI).

local filetypes = {
	"bash",
	"c",
	"html",
	"javascript",
	"json",
	"lua",
	"markdown",
	"rust",
	"typescript",
	"typescriptreact",
	"vim",
}

vim.api.nvim_create_autocmd("FileType", {
	pattern = filetypes,
	callback = function(args)
		local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype) or vim.bo[args.buf].filetype
		local ok = pcall(vim.treesitter.start, args.buf, lang)
		if ok then
			vim.bo[args.buf].indentexpr = "v:lua.require'vim.treesitter'.indentexpr()"
		end
	end,
})
