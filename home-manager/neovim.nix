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
      rose-pine
    ];

    initLua = ''
      -- Use rose pine theme
      require("rose-pine").setup({
        variant = "main",
      })
      vim.cmd("colorscheme rose-pine")
    '';
  };
}
