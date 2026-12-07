{
  lib,
}:

let
  # Rosé Pine palette
  # https://rosepinetheme.com/en/palette/
  palette = {
    subtle = "#908caa";
    text = "#e0def4";
    love = "#eb6f92";
    gold = "#f6c177";
    rose = "#ebbcba";
    pine = "#31748f";
    foam = "#9ccfd8";
    iris = "#c4a7e7";
  };

  # Rosé Pine accent hex colors
  accentHexes = with palette; [
    love
    gold
    rose
    pine
    foam
    iris
  ];

  # Convert a hex color to an RGB color
  # Example: #ebbcba -> { r = 235; g = 188; b = 186; }
  convertHexToRgb =
    hex:
    let
      channel = offset: lib.fromHexString (builtins.substring offset 2 hex);
    in
    {
      r = channel 1;
      g = channel 3;
      b = channel 5;
    };

  # Compute the distance between two RGB colors using redmean
  # https://en.wikipedia.org/wiki/Color_difference#sRGB
  computeRgbDistance =
    rgb1: rgb2:
    let
      meanR = (rgb1.r + rgb2.r) / 2;
      deltaR = rgb1.r - rgb2.r;
      deltaG = rgb1.g - rgb2.g;
      deltaB = rgb1.b - rgb2.b;

      # Scale weights by 256 to stay in pure integer math
      weightR = 512 + meanR;
      weightG = 1024;
      weightB = 767 - meanR;
    in
    (weightR * deltaR * deltaR) + (weightG * deltaG * deltaG) + (weightB * deltaB * deltaB);

  # Find the Rosé Pine accent hex color with the smallest redmean distance to
  # the target RGB color
  findClosestAccentHex =
    targetRgb:
    let
      pickCloserHex =
        closestHex: candidateHex:
        let
          candidateRgb = convertHexToRgb candidateHex;
          closestRgb = convertHexToRgb closestHex;
          candidateRgbDistance = computeRgbDistance targetRgb candidateRgb;
          closestRgbDistance = computeRgbDistance targetRgb closestRgb;
        in
        if candidateRgbDistance < closestRgbDistance then candidateHex else closestHex;
    in
    lib.foldl' pickCloserHex (lib.head accentHexes) (lib.tail accentHexes);

  # Map an RGB color to the closest readable Rosé Pine hex color:
  # - Dark colors -> subtle
  # - Neutral grays -> text
  # - Saturated colors -> closest accent via redmean
  convertRgbToRosePineHex =
    rgb:
    let
      brightness = lib.max rgb.r (lib.max rgb.g rgb.b);
      darkestChannel = lib.min rgb.r (lib.min rgb.g rgb.b);
      saturationSpread = brightness - darkestChannel;
      isDark = brightness < 100;
      isNeutralGray = saturationSpread < 25;
    in
    if isDark then
      palette.subtle
    else if isNeutralGray then
      palette.text
    else
      findClosestAccentHex rgb;

  # Map a hex color to the closest readable Rosé Pine hex color
  convertHexToRosePineHex = hex: convertRgbToRosePineHex (convertHexToRgb hex);
in
{
  inherit
    convertHexToRosePineHex
    ;
}
