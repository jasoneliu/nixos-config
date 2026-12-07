{
  pkgs,
  ...
}:
{
  programs.neovim = {
    enable = true;

    defaultEditor = true;

    # Alias vi and vim to Neovim
    viAlias = true;
    vimAlias = true;

    plugins = with pkgs.vimPlugins; [
      nvim-treesitter.withAllGrammars
      rose-pine
    ];

    initLua = ''
      -- Enable syntax highlighting
      vim.api.nvim_create_autocmd("FileType", {
        callback = function()
          pcall(vim.treesitter.start)
        end,
      })

      -- Use Rosé Pine theme
      require("rose-pine").setup({
        variant = "main",
      })
      vim.cmd("colorscheme rose-pine")
    '';
  };
}
