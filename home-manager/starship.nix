{
  pkgs,
  ...
}:

let
  # Load the Nerd Font Symbols preset
  # https://starship.rs/presets/nerd-font
  nerdFontSymbolsPreset = builtins.fromTOML (
    builtins.readFile "${pkgs.starship}/share/starship/presets/nerd-font-symbols.toml"
  );

  # Append an extra space to module symbols so Kitty renders icons at 2-cell
  # width while keeping a trailing space before text
  spacedNerdFontSymbolsPreset = builtins.mapAttrs (
    _: moduleConfig:
    if moduleConfig ? symbol then
      moduleConfig // { symbol = "${moduleConfig.symbol} "; }
    else
      moduleConfig
  ) nerdFontSymbolsPreset;
in
{
  programs.starship = {
    enable = true;

    enableZshIntegration = true;

    settings = spacedNerdFontSymbolsPreset;
  };
}
