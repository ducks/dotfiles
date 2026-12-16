-- Use Neovim's built-in Markdown injections with the legacy Treesitter plugin.
-- Its older code-fence directive expects the pre-0.12 capture API.
local markdown_injections = vim.env.VIMRUNTIME .. "/queries/markdown/injections.scm"
vim.treesitter.query.set("markdown", "injections", table.concat(vim.fn.readfile(markdown_injections), "\n"))

require('config.lazy')
