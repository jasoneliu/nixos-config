{
  programs.zsh = {
    enable = true;

    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history.size = 100000;

    # Configure keybinds
    initContent = ''
      # Map ctrl+backspace to delete previous word
      bindkey "^H" backward-kill-word

      # Map ctrl+left to go to previous word
      bindkey "^[[1;5D" backward-word

      # Map ctrl+right to go to next word
      bindkey "^[[1;5C" forward-word
    '';
  };
}
