{
  config,
  lib,
  pkgs,
  self,
  ...
}:

let
  rosePine = import (self + "/lib/rose-pine.nix") { inherit lib; };

  addons = pkgs.nur.repos.rycee.firefox-addons;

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
      sidebar = surface;
      sidebar_text = text;
      sidebar_border = surface;
      sidebar_highlight = highlightMed;
      sidebar_highlight_text = text;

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

  # Convert an addon to its toolbar ID, used to configure its placement in the toolbar
  # Examples:
  # - "uBlock0@raymondhill.net" -> "ublock0_raymondhill_net-browser-action"
  # - "{446900e4-71c2-419f-a6a7-df9c091e268b}" -> "_446900e4-71c2-419f-a6a7-df9c091e268b_-browser-action"
  convertAddonToToolbarId =
    addon:
    "${
      lib.toLower (builtins.replaceStrings [ "@" "." "{" "}" ] [ "_" "_" "_" "_" ] addon.addonId)
    }-browser-action";

  bitwardenToolbarId = convertAddonToToolbarId addons.bitwarden;
  ublockToolbarId = convertAddonToToolbarId addons.ublock-origin;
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
        "${addons.bitwarden.addonId}" = {
          private_browsing = true;
        };
        "${addons.ublock-origin.addonId}" = {
          private_browsing = true;
        };
      };

      # Hide bookmarks toolbar by default
      DisplayBookmarksToolbar = "never";

      # Disable user messaging
      UserMessaging = {
        ExtensionRecommendations = false;
        FeatureRecommendations = false;
        UrlbarInterventions = false;
        SkipOnboarding = true;
        MoreFromMozilla = false;
      };
    };

    profiles.dev-edition-default = with rosePine.palette; {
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

        # Configure toolbar
        "browser.uiCustomization.state" = builtins.toJSON {
          placements = {
            nav-bar = [
              "sidebar-button"
              "back-button"
              "forward-button"
              "customizableui-special-spring1"
              "urlbar-container"
              "customizableui-special-spring2"
              "downloads-button"
              "unified-extensions-button"
              bitwardenToolbarId
              ublockToolbarId
            ];
          };
          currentVersion = 28;
        };

        "devtools.chrome.enabled" = true;
        "devtools.debugger.remote-enabled" = true;
        "extensions.autoDisableScopes" = 0;
        "extensions.activeThemeID" = firefoxThemeId;

        # Configure sidebar and vertical tabs
        "sidebar.revamp" = true;
        "sidebar.verticalTabs" = true;
        "sidebar.visibility" = "always-show";
        "sidebar.main.tools" = "bookmarks,history,${addons.bitwarden.addonId}";

        "signon.management.page.breach-alerts.enabled" = false;
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        "ui.textSelectBackground" = rose;
        "ui.textSelectForeground" = base;
        "widget.use-xdg-desktop-portal.settings" = 0;
        "xpinstall.signatures.required" = false;
      };

      # Customize chrome (shell) styles
      userChrome = ''
        /* Override global color tokens */
        :root {
          --button-text-color-primary: ${base} !important;
          --color-accent-primary: ${rose} !important;
          --color-accent-primary-hover: ${rose} !important;
          --color-accent-primary-active: ${rose} !important;
        }

        /* Hide vertical spacer in toolbar */
        #vertical-spacer {
          display: none !important;
        }

        /* Hide close button in toolbar */
        .titlebar-close {
          display: none !important;
        }
      '';

      # Customize page styles
      userContent = ''
        /* Set new tab background color */
        @-moz-document url("about:newtab") {
          html {
            background-color: ${surface};
          }
        }

        /* Override internal about:... page color tokens */
        @-moz-document url-prefix("about:") {
          /* Override global color tokens */
          :root {
            /* Surfaces */
            --background-color-box: ${surface} !important;
            --background-color-canvas: ${base} !important;
            --background-color-list-item-hover: ${overlay} !important;
            --border-color: ${highlightHigh} !important;

            /* Buttons */
            --button-background-color-active: ${highlightMed} !important;
            --button-background-color-hover: ${overlay} !important;
            --button-text-color-primary: ${base} !important;

            /* Accents */
            --color-accent-primary: ${rose} !important;
            --color-accent-primary-hover: ${rose} !important;
            --color-accent-primary-active: ${rose} !important;

            /* Inputs */
            --input-border-color: ${highlightHigh} !important;

            /* Tables */
            --table-background-color: ${surface} !important;
            --table-border-color: ${highlightHigh} !important;
            --table-row-background-color-alternate: ${surface} !important;

            /* Text */
            --text-color: ${text} !important;
            --text-color-deemphasized: ${subtle} !important;
          }

          /* Override box button/link color tokens */
          moz-box-button,
          moz-box-link {
            --box-button-background-color-active: ${highlightMed} !important;
            --box-button-background-color-hover: ${overlay} !important;
          }

          /* Override sidebar navigation button color tokens */
          moz-page-nav-button {
            --page-nav-button-background-color-active: ${highlightMed} !important;
            --page-nav-button-background-color-hover: ${overlay} !important;
          }
        }
      '';

      # Install extensions
      extensions.packages =
        (with addons; [
          bitwarden
          ublock-origin
        ])
        ++ [
          firefoxTheme
        ];
    };
  };
}
