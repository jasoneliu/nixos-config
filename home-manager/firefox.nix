{
  config,
  pkgs,
  ...
}:
{
  programs.firefox = {
    enable = true;

    configPath = "${config.xdg.configHome}/mozilla/firefox";

    profiles.default = {
      id = 0;
      name = "default";
      isDefault = true;

      settings = {
        "browser.search.region" = "US";
        "browser.shell.checkDefaultBrowser" = false;
        "browser.startup.page" = 3; # Open previous windows and tabs
        "browser.aboutConfig.showWarning" = false;
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
      };

      extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
        bitwarden
        ublock-origin
      ];
    };
  };
}
