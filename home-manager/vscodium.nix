{
  pkgs,
  ...
}:
{
  programs.vscodium = {
    enable = true;

    package = pkgs.vscodium;

    profiles.default = {
      extensions = with pkgs.vscode-extensions; [
        jnoortheen.nix-ide
        esbenp.prettier-vscode
        mvllow.rose-pine
      ];

      userSettings = {
        "telemetry.enableTelemetry" = false;

        # Font
        "editor.fontFamily" = "'Iosevka', monospace";
        "editor.fontLigatures" = false;
        "terminal.integrated.fontFamily" = "'Iosevka', monospace";

        # Theme
        "workbench.colorTheme" = "Rosé Pine";
        "workbench.iconTheme" = "rose-pine-icons";

        # Formatting
        "editor.formatOnSave" = true;
        "editor.rulers" = [ 80 ];
        "prettier.printWidth" = 80;
        "prettier.proseWrap" = "always";
      };
    };
  };
}
