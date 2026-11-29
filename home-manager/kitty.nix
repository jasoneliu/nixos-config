{
  programs.kitty = {
    enable = true;

    keybindings = {
      # Map ctrl+backspace to delete previous word
      "ctrl+backspace" = "send_text all \\x17";
    };

    settings = {
      background_opacity = 0.9;
      enable_audio_bell = false;
    };

    themeFile = "rose-pine";
  };
}
