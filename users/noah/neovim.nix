_: {
  programs.nixvim = {
    enable = true;

    colorschemes.gruvbox.enable = true;

    opts = {
      # Indentation & tabs
      expandtab = true;
      tabstop = 2;
      shiftwidth = 2;
      softtabstop = 2;
      smarttab = true;
      shiftround = true;
      smartindent = true;
      autoindent = true;

      # Wrapping
      wrap = true;
      linebreak = true;
      breakindent = true;
      breakindentopt = "shift:2";
      showbreak = "↳ ";

      # Search
      ignorecase = true;
      smartcase = true;
      hlsearch = true;
      incsearch = true;

      # UI & navigation
      number = true;
      relativenumber = true;
      signcolumn = "yes";
      cursorline = true;
      termguicolors = true;
      scrolloff = 8;
      sidescrolloff = 8;
      wrapscan = true;

      # Editing, clipboard & files
      backspace = [
        "indent"
        "eol"
        "start"
      ];
      clipboard = "unnamedplus";
      swapfile = false;
      backup = false;
      undofile = true;
      undodir.__raw = ''vim.fn.stdpath("state") .. "/undo"'';
      completeopt = [
        "menuone"
        "noselect"
      ];

      # Folding
      foldmethod = "indent";
      foldlevel = 99;
    };

    plugins = {
      blink-cmp.enable = true;

      treesitter = {
        enable = true;
        settings = {
          highlight.enable = true;
          indent.enable = true;
        };
      };

      conform-nvim = {
        enable = true;
        settings = {
          format_on_save = {
            lsp_format = "fallback";
            timeout_ms = 500;
          };
          formatters_by_ft = {
            nix = [ "nixfmt" ];
            rust = [ "rustfmt" ];
            python = [ "ruff_format" ];
            typescript = [ "prettier" ];
          };
        };
      };

      fzf-lua.enable = true;
      gitsigns.enable = true;
      oil.enable = true;

      lsp = {
        enable = true;
        servers = {
          nixd = {
            enable = true;
            package = null;
            settings = {
              formatting.command = [ "nixfmt" ];
            };
          };
          rust_analyzer = {
            enable = true;
            installCargo = false;
            installRustc = false;
            installRustfmt = false;
            settings.rust-analyzer.check.command = "clippy";
          };
          ts_ls = {
            enable = true;
            package = null;
          };
        };
      };
    };
  };
}
