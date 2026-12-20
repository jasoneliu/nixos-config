{
  config,
  lib,
  pkgs,
  self,
  ...
}:

let
  rosePine = import (self + "/lib/rose-pine.nix") { inherit lib; };

  firefoxThemeId = "rose-pine-theme@local";

  # Define theme colors
  firefoxThemeManifest = builtins.toJSON {
    manifest_version = 2;
    name = "Rosé Pine";
    version = "1.0";
    browser_specific_settings.gecko.id = firefoxThemeId;
    theme.colors = with rosePine.palette; {
      # Frame
      frame = base;
      frame_inactive = base;

      # Sidebar
      sidebar = base;
      sidebar_text = text;
      sidebar_border = overlay;
      sidebar_highlight = overlay;
      sidebar_highlight_text = rose;

      # Tabs
      tab_background_text = subtle;
      tab_selected = overlay;
      tab_text = text;
      tab_line = rose;
      tab_loading = rose;

      # Toolbar
      toolbar = surface;
      toolbar_text = text;
      toolbar_top_separator = base;
      toolbar_bottom_separator = base;

      # Address bar
      toolbar_field = surface;
      toolbar_field_text = text;
      toolbar_field_border = highlightHigh;
      toolbar_field_focus = surface;
      toolbar_field_text_focus = text;
      toolbar_field_border_focus = rose;
      toolbar_field_highlight = rose;
      toolbar_field_highlight_text = base;

      # Popups
      popup = surface;
      popup_text = text;
      popup_border = highlightHigh;
      popup_highlight = highlightMed;
      popup_highlight_text = rose;

      # Buttons
      button_background_hover = overlay;
      button_background_active = highlightMed;

      # Icons
      icons = subtle;
      icons_attention = rose;
    };
  };

  # Package the manifest into an .xpi file
  firefoxThemeXpi =
    pkgs.runCommand "rose-pine-theme.xpi"
      {
        nativeBuildInputs = [ pkgs.zip ];
      }
      ''
        mkdir -p theme
        cp ${pkgs.writeText "manifest.json" firefoxThemeManifest} theme/manifest.json
        (cd theme && zip -r "$out" manifest.json)
      '';

  # Convert .xpi file into a Firefox theme
  firefoxTheme = pkgs.nur.repos.rycee.firefox-addons.buildFirefoxXpiAddon {
    pname = "rose-pine-firefox-theme";
    version = "1.0";
    addonId = firefoxThemeId;
    url = "file://${firefoxThemeXpi}";
    sha256 = builtins.hashFile "sha256" firefoxThemeXpi;
    meta = { };
  };
in
{
  programs.firefox = {
    enable = true;

    package = pkgs.firefox-devedition;

    configPath = "${config.xdg.configHome}/mozilla/firefox";

    policies = {
      DontCheckDefaultBrowser = true;

      # Configure new windows and tabs
      Homepage = {
        URL = "about:newtab";
        StartPage = "previous-session";
        Locked = true;
      };
      NewTabPage = false;

      # Disable some options in Firefox suggest
      FirefoxSuggest = {
        WebSuggestions = false;
        SponsoredSuggestions = false;
        ImproveSuggest = false;
        Locked = true;
      };

      # Disable save and autofill for passwords, payments, and addresses
      OfferToSaveLogins = false;
      PasswordManagerEnabled = false;
      AutofillCreditCardEnabled = false;
      AutofillAddressEnabled = false;

      # Disable AI features except translation
      AIControls = {
        Default = {
          Value = "blocked";
          Locked = true;
        };
        Translations = {
          Value = "available";
          Locked = true;
        };
      };

      # Disable misc features
      DisableFirefoxStudies = true;
      DisablePocket = true;
      DisableRemoteImprovements = true;
      DisableTelemetry = true;

      # Enable extensions in private browsing
      ExtensionSettings = {
        "${pkgs.nur.repos.rycee.firefox-addons.bitwarden.addonId}" = {
          private_browsing = true;
        };
        "${pkgs.nur.repos.rycee.firefox-addons.ublock-origin.addonId}" = {
          private_browsing = true;
        };
      };

      # Disable user messaging
      UserMessaging = {
        ExtensionRecommendations = false;
        FeatureRecommendations = false;
        UrlbarInterventions = false;
        SkipOnboarding = true;
        MoreFromMozilla = false;
      };
    };

    profiles.dev-edition-default = {
      id = 0;
      isDefault = true;

      # Disable some search engines
      search = {
        force = true;
        engines = {
          "bing".metaData.hidden = true;
          "ebay".metaData.hidden = true;
          "perplexity".metaData.hidden = true;
        };
      };

      # Configure about:config
      settings = {
        "browser.aboutConfig.showWarning" = false;
        "browser.search.region" = "US";
        "browser.urlbar.suggest.trending" = false;
        "devtools.chrome.enabled" = true;
        "devtools.debugger.remote-enabled" = true;
        "extensions.autoDisableScopes" = 0;
        "extensions.activeThemeID" = firefoxThemeId;

        # Configure sidebar and vertical tabs
        "sidebar.revamp" = true;
        "sidebar.verticalTabs" = true;
        "sidebar.visibility" = "always-show";
        "sidebar.main.tools" = "bookmarks,history,syncedtabs";

        "signon.management.page.breach-alerts.enabled" = false;
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        "ui.textSelectBackground" = rosePine.palette.rose;
        "ui.textSelectForeground" = rosePine.palette.base;
        "widget.use-xdg-desktop-portal.settings" = 0;
        "xpinstall.signatures.required" = false;
      };

      # Customize chrome (shell) styles
      userChrome = ''
        /* Override global color tokens */
        :root {
          --button-text-color-primary: ${rosePine.palette.base} !important;
          --color-accent-primary: ${rosePine.palette.rose} !important;
          --color-accent-primary-hover: ${rosePine.palette.rose} !important;
          --color-accent-primary-active: ${rosePine.palette.rose} !important;
        }
      '';

      # Customize page styles
      userContent = ''
        /* Set new tab background color */
        @-moz-document url("about:newtab") {
          html {
            background-color: ${rosePine.palette.surface};
          }
        }

        /* Override internal about:... page color tokens */
        @-moz-document url-prefix("about:") {
          /* Override global color tokens */
          :root {
            /* Surfaces */
            --background-color-box: ${rosePine.palette.surface} !important;
            --background-color-canvas: ${rosePine.palette.base} !important;
            --background-color-list-item-hover: ${rosePine.palette.overlay} !important;
            --border-color: ${rosePine.palette.highlightHigh} !important;

            /* Buttons */
            --button-background-color-active: ${rosePine.palette.highlightMed} !important;
            --button-background-color-hover: ${rosePine.palette.overlay} !important;
            --button-text-color-primary: ${rosePine.palette.base} !important;

            /* Accents */
            --color-accent-primary: ${rosePine.palette.rose} !important;
            --color-accent-primary-hover: ${rosePine.palette.rose} !important;
            --color-accent-primary-active: ${rosePine.palette.rose} !important;

            /* Inputs */
            --input-border-color: ${rosePine.palette.highlightHigh} !important;

            /* Tables */
            --table-background-color: ${rosePine.palette.surface} !important;
            --table-border-color: ${rosePine.palette.highlightHigh} !important;
            --table-row-background-color-alternate: ${rosePine.palette.surface} !important;

            /* Text */
            --text-color: ${rosePine.palette.text} !important;
            --text-color-deemphasized: ${rosePine.palette.subtle} !important;
          }

          /* Override box button/link color tokens */
          moz-box-button,
          moz-box-link {
            --box-button-background-color-active: ${rosePine.palette.highlightMed} !important;
            --box-button-background-color-hover: ${rosePine.palette.overlay} !important;
          }

          /* Override sidebar navigation button color tokens */
          moz-page-nav-button {
            --page-nav-button-background-color-active: ${rosePine.palette.highlightMed} !important;
            --page-nav-button-background-color-hover: ${rosePine.palette.overlay} !important;
          }
        }
      '';

      # Install extensions
      extensions.packages =
        (with pkgs.nur.repos.rycee.firefox-addons; [
          bitwarden
          ublock-origin
        ])
        ++ [
          firefoxTheme
        ];
    };
  };
}
