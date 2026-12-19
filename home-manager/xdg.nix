{
  pkgs,
  ...
}:
{
  xdg = {
    # Set Yazi as default file chooser
    configFile."xdg-desktop-portal-termfilechooser/config".text = ''
      [filechooser]
      cmd=${pkgs.xdg-desktop-portal-termfilechooser}/share/xdg-desktop-portal-termfilechooser/yazi-wrapper.sh
      default_dir=$HOME
    '';

    # Configure XDG desktop portal
    portal = {
      enable = true;
      extraPortals = [
        pkgs.xdg-desktop-portal-termfilechooser
        pkgs.xdg-desktop-portal-gtk
      ];
      config.niri = {
        default = [ "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
      };
    };

    # Configure default application per file type
    mimeApps = {
      enable = true;
      defaultApplications = {
        # Image
        "image/png" = [ "imv.desktop" ];
        "image/jpeg" = [ "imv.desktop" ];
        "image/webp" = [ "imv.desktop" ];
        "image/gif" = [ "imv.desktop" ];
        "image/svg+xml" = [ "imv.desktop" ];
        "image/bmp" = [ "imv.desktop" ];
        "image/tiff" = [ "imv.desktop" ];
        "image/avif" = [ "imv.desktop" ];
        "image/heif" = [ "imv.desktop" ];
        "image/x-icon" = [ "imv.desktop" ]; # .ico

        # Video
        "video/mp4" = [ "mpv.desktop" ];
        "video/x-matroska" = [ "mpv.desktop" ]; # .mkv
        "video/webm" = [ "mpv.desktop" ];
        "video/quicktime" = [ "mpv.desktop" ]; # .mov
        "video/x-msvideo" = [ "mpv.desktop" ]; # .avi
        "video/mpeg" = [ "mpv.desktop" ];
        "video/ogg" = [ "mpv.desktop" ];

        # Audio
        "audio/mpeg" = [ "mpv.desktop" ]; # .mp3
        "audio/mp4" = [ "mpv.desktop" ]; # .m4a
        "audio/x-m4a" = [ "mpv.desktop" ]; # .m4a
        "audio/flac" = [ "mpv.desktop" ];
        "audio/ogg" = [ "mpv.desktop" ];
        "audio/opus" = [ "mpv.desktop" ];
        "audio/wav" = [ "mpv.desktop" ];
        "audio/x-wav" = [ "mpv.desktop" ]; # .wav
        "audio/aac" = [ "mpv.desktop" ];
        "audio/webm" = [ "mpv.desktop" ];
        "audio/x-matroska" = [ "mpv.desktop" ]; # .mka

        # Web browser
        "text/html" = [ "firefox-devedition.desktop" ];
        "x-scheme-handler/http" = [ "firefox-devedition.desktop" ];
        "x-scheme-handler/https" = [ "firefox-devedition.desktop" ];
        "x-scheme-handler/about" = [ "firefox-devedition.desktop" ];
        "x-scheme-handler/unknown" = [ "firefox-devedition.desktop" ];
      };
    };
  };
}
