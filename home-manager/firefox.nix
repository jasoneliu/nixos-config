{
  config,
  pkgs,
  ...
}:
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
        "extensions.autoDisableScopes" = 0;

        # Configure vertical tabs
        "sidebar.revamp" = true;
        "sidebar.verticalTabs" = true;
        "sidebar.visibility" = "always-show";

        "signon.management.page.breach-alerts.enabled" = false;
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        "xpinstall.signatures.required" = false;
      };

      # Install extensions
      extensions = {
        packages = with pkgs.nur.repos.rycee.firefox-addons; [
          bitwarden
          ublock-origin
        ];
      };
    };
  };
}
