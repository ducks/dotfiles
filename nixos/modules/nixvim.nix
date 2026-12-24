{ pkgs, ... }:

let
  nixvim = import (builtins.fetchGit {
    url = "https://github.com/nix-community/nixvim";
    ref = "nixos-25.05";
  });
in
{
  imports =
    [
      nixvim.nixosModules.nixvim
    ];

  programs = {
    nixvim = {
      enable = true;
      autoCmd = [
        {
          event = [ "BufWritePre" ];
          pattern = [ "*" ];
          command = ":%s/\\s\\+$//e";
        }
      ];
      defaultEditor = true;
      extraPlugins = [
        pkgs.vimPlugins.gruvbox
        pkgs.vimPlugins.glow-nvim
        (pkgs.vimUtils.buildVimPlugin {
          pname = "nvim-vandelay";
          version = "2025-07-10";
          src = pkgs.fetchFromGitHub {
            owner = "ducks";
            repo = "nvim-vandelay";
            rev = "main";  # or a specific commit SHA
            sha256 = "0xiqs3dmca1x5310z2p0d1x91d6l3cnmnf83m47rnv6bin58zkv5";
          };
        })
      ];
      colorscheme = "gruvbox";

      globals = {
        mapleader = " ";
      };

      # TODO: modularize nixvim config
      opts = {
        background = "dark";
        number = true;

        colorcolumn = "80";

        updatetime = 50;

        hlsearch = false;
        ignorecase = true;

        swapfile = false;

        tabstop = 2;
        shiftwidth = 2;
        expandtab = true;
        smartindent = true;
      };

      plugins = {
        lsp = {
          enable = true;


          keymaps = {
            diagnostic = {
              "<leader>j" = "goto_next";
              "<leader>k" = "goto_prev";
            };
          };

          servers = {
            ts_ls.enable = true; # TS/JS
            lua_ls.enable = true; # lua
          };
        };

        luasnip = {
          enable = true;
        };

        nvim-autopairs = {
          enable = true;
        };

        rustaceanvim = {
          enable = true;
          settings = {
            server = {
              standalone = true;
            };
          };
        };

        lualine = {
          enable = true;
        };

        cmp-nvim-lsp = {
          enable = true;
        };

        cmp = {
          enable = true;
          autoEnableSources = true;

          settings = {
            mapping = {
              "<Tab>" = "cmp.mapping(cmp.mapping.select_next_item(), {'i', 's'})";
              "<C-j>" = "cmp.mapping.select_next_item()";
              "<C-k>" = "cmp.mapping.select_prev_item()";
              "<C-e>" = "cmp.mapping.abort()";
              "<C-b>" = "cmp.mapping.scroll_docs(-4)";
              "<C-f>" = "cmp.mapping.scroll_docs(4)";
              "<C-Space>" = "cmp.mapping.complete()";
              "<C-CR>" = "cmp.mapping.confirm({ select = true })";
            };

            snippet = {
              expand = "function(args) require('luasnip').lsp_expand(args.body) end";
            };

            sources = [
              { name = "nvim_lsp"; }
              { name = "nvim_lua"; }
              { name = "path"; }
              { name = "buffer"; }
              { name = "luasnip"; }
            ];
          };
        };

        treesitter = {
          enable = true;
        };

      };

      extraConfigLua = ''
        -- Side-by-side markdown preview with glow
        local preview_buf = nil
        local preview_win = nil
        local preview_term = nil

        local function update_preview()
          local current_file = vim.fn.expand('%:p')
          if vim.fn.filereadable(current_file) == 0 then
            return
          end

          -- Create split if doesn't exist
          if not preview_win or not vim.api.nvim_win_is_valid(preview_win) then
            vim.cmd('vsplit')
            vim.cmd('wincmd l')
            preview_win = vim.api.nvim_get_current_win()

            -- Create terminal buffer running glow
            preview_term = vim.fn.termopen('glow ' .. vim.fn.shellescape(current_file), {
              on_exit = function()
                preview_term = nil
              end
            })
            preview_buf = vim.api.nvim_get_current_buf()

            vim.cmd('wincmd h')
          else
            -- Update existing preview
            if preview_term then
              vim.fn.jobstop(preview_term)
            end

            -- Clear and update the terminal
            vim.api.nvim_buf_set_option(preview_buf, 'modifiable', true)
            vim.api.nvim_buf_set_lines(preview_buf, 0, -1, false, {})

            vim.api.nvim_win_call(preview_win, function()
              preview_term = vim.fn.termopen('glow ' .. vim.fn.shellescape(current_file))
            end)
          end
        end

        vim.api.nvim_create_user_command('MarkdownPreview', update_preview, {})

        -- Auto-update on save
        vim.api.nvim_create_autocmd("BufWritePost", {
          pattern = "*.md",
          callback = function()
            if preview_win and vim.api.nvim_win_is_valid(preview_win) then
              update_preview()
            end
          end,
        })

        -- Strip "fancy" Unicode characters (smart quotes, em/en dashes, etc.)
        -- on save so committed prose stays ASCII-clean.
        vim.api.nvim_create_autocmd("BufWritePre", {
          pattern = "*",
          callback = function()
            local substitutions = {
              ["\u{201C}"] = '"',   -- left double quote
              ["\u{201D}"] = '"',   -- right double quote
              ["\u{2018}"] = "'",   -- left single quote
              ["\u{2019}"] = "'",   -- right single quote
              ["\u{2014}"] = "--",  -- em dash
              ["\u{2013}"] = "-",   -- en dash
              ["\u{2026}"] = "...", -- ellipsis
              ["\u{00A0}"] = " ",   -- non-breaking space
              ["\u{2010}"] = "-",   -- hyphen (non-ASCII)
              ["\u{00AB}"] = "<<",  -- left guillemet
              ["\u{00BB}"] = ">>",  -- right guillemet
              ["\u{2022}"] = "*",   -- bullet
            }

            for from, to in pairs(substitutions) do
              vim.cmd(string.format("silent %%s/%s/%s/ge", from, to))
            end
          end,
        })

        _G.unwrap_markdown_paragraphs = dofile("${../../nvim/lua/markdown_unwrap.lua}").apply
      '';

      keymaps = [
        {
          mode = "n";
          key = "<leader>w";
          action = "<cmd>write<cr>";
        }
        {
          mode = "n";
          key = "<leader>q";
          action = "<cmd>quit<cr>";
        }
        {
          mode = "n";
          key = "<leader><leader>";
          action = "/";
          options = {
            silent = true;
            noremap = true;
          };
        }
        {
          mode = "n";
          key = "<leader>mi";
          action = "<cmd>lua require('vandelay').format_current_line()<cr>";
          options = {
            noremap = true;
            silent = true;
          };
        }
        {
          mode = "n";
          key = "<leader>mp";
          action = "<cmd>MarkdownPreview<cr>";
          options = {
            desc = "Open markdown preview in split";
          };
        }
        {
          mode = "n";
          key = "<leader>mu";
          action = "<cmd>lua _G.unwrap_markdown_paragraphs()<cr>";
          options = {
            desc = "Unwrap hard-wrapped paragraphs";
            noremap = true;
            silent = true;
          };
        }
      ];
    };
  };
}
