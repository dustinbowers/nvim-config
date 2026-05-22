return {
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPost" },
		cmd = { "LspInfo", "LspInstall", "LspUninstall", "Mason" },
		dependencies = {
			"williamboman/mason.nvim",
			"williamboman/mason-lspconfig.nvim",
			"hrsh7th/cmp-nvim-lsp",
			"nvimtools/none-ls.nvim",
			"folke/neodev.nvim",
			{ "j-hui/fidget.nvim", tag = "legacy" },
		},
		config = function()
			local null_ls = require("null-ls")
			local map_lsp_keybinds = require("user.keymaps").map_lsp_keybinds

			require("neodev").setup()

			require("mason").setup({
				ui = { border = "rounded" },
			})

			local servers = {
				bashls = {},
				cssls = {},
				html = {},
				jsonls = {},
				lua_ls = {
					settings = {
						Lua = {
							workspace = { checkThirdParty = false },
							telemetry = { enabled = false },
						},
					},
				},
				pylsp = {},
				rust_analyzer = {},
				tailwindcss = {},
				ts_ls = {},
			}

			require("mason-lspconfig").setup({
				ensure_installed = vim.tbl_keys(servers),
				automatic_enable = true,
			})

			local capabilities = require("cmp_nvim_lsp").default_capabilities(
				vim.lsp.protocol.make_client_capabilities()
			)

			vim.lsp.config("*", {
				capabilities = capabilities,
			})

			for name, config in pairs(servers) do
				vim.lsp.config(name, config)
			end

			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(args)
					local bufnr = args.buf
					map_lsp_keybinds(bufnr)

					vim.api.nvim_buf_create_user_command(bufnr, "Format", function(_)
						vim.lsp.buf.format({
							filter = function(format_client)
								return format_client.name ~= "ts_ls" or not null_ls.is_registered("prettier")
							end,
						})
					end, { desc = "LSP: Format current buffer with LSP" })
				end,
			})

			local formatting = null_ls.builtins.formatting
			null_ls.setup({
				border = "rounded",
				sources = {
					formatting.stylua,
					formatting.prettierd,
				},
			})

			vim.diagnostic.config({
				float = { border = "rounded" },
			})
		end,
	},
}
