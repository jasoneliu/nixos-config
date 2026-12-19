{
  lib,
  pkgs,
  self,
  ...
}:

let
  rosePine = import (self + "/lib/rose-pine.nix") { inherit lib; };

  # Load Starship's default config schema
  defaultSchema = builtins.fromJSON (
    builtins.readFile "${pkgs.starship}/share/starship/config-schema.json"
  );

  # Load the Nerd Font Symbols preset
  # https://starship.rs/presets/nerd-font
  nerdFontSymbolsPreset = builtins.fromTOML (
    builtins.readFile "${pkgs.starship}/share/starship/presets/nerd-font-symbols.toml"
  );

  # Custom Nerd Font Symbols preset where each module:
  # - Appends an extra space to module symbols so Kitty renders icons at 2-cell
  #   width while keeping a trailing space before text
  # - Recolors its default style into Rosé Pine colors
  customNerdFontSymbolsPreset = builtins.mapAttrs (
    moduleName: moduleConfig:
    if !builtins.isAttrs moduleConfig then
      moduleConfig
    else
      let
        spacedSymbol = "${moduleConfig.symbol} ";
        defaultStyle = defaultSchema.properties.${moduleName}.default.style or null;
        recoloredStyle =
          let
            tokens = lib.splitString " " defaultStyle;
            recoloredTokens = map rosePine.recolorStyleTokenToRosePine tokens;
          in
          lib.concatStringsSep " " recoloredTokens;
      in
      moduleConfig
      // lib.optionalAttrs (moduleConfig ? symbol) {
        symbol = spacedSymbol;
      }
      // lib.optionalAttrs (defaultStyle != null) {
        style = recoloredStyle;
      }
  ) nerdFontSymbolsPreset;
in
{
  programs.starship = {
    enable = true;

    settings = customNerdFontSymbolsPreset;
  };
}
