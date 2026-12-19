{
  lib,
}:

let
  # Rosé Pine palette
  # https://rosepinetheme.com/en/palette/
  palette = {
    base = "#191724";
    surface = "#1f1d2e";
    overlay = "#26233a";
    muted = "#6e6a86";
    subtle = "#908caa";
    text = "#e0def4";
    love = "#eb6f92";
    gold = "#f6c177";
    rose = "#ebbcba";
    pine = "#31748f";
    foam = "#9ccfd8";
    iris = "#c4a7e7";
    highlightLow = "#21202e";
    highlightMed = "#403d52";
    highlightHigh = "#524f67";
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

  # Convert a hex color and alpha value to a CSS rgba() string
  # Example: "#ebbcba" 0.6 -> "rgba(235, 188, 186, 0.6)"
  convertHexToRgba =
    hex: alpha:
    let
      rgb = convertHexToRgb hex;
    in
    "rgba(${toString rgb.r}, ${toString rgb.g}, ${toString rgb.b}, ${toString alpha})";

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

  # Channel intensity values for each axis of the 6x6x6 xterm-256 color cube
  cubeLevels = [
    0
    95
    135
    175
    215
    255
  ];

  # Convert an xterm-256 color index (0-255) to an RGB color
  # https://www.ditig.com/256-colors-cheat-sheet
  # https://robotmoon.com/256-colors/
  convertXterm256ToRgb =
    index:

    # Convert 16 ANSI colors, e.g. 0 (black), 1 (red), etc.
    # Returns null since Kitty already converts them to Rosé Pine
    if index < 16 then
      null

    # Convert 216 colors in 6x6x6 color cube
    else if index < 232 then
      let
        cubeIndex = index - 16;
      in
      {
        r = builtins.elemAt cubeLevels (cubeIndex / 36);
        g = builtins.elemAt cubeLevels ((lib.mod cubeIndex 36) / 6);
        b = builtins.elemAt cubeLevels (lib.mod cubeIndex 6);
      }

    # Convert 24 gray colors in linear ramp
    else
      let
        grayIndex = index - 232;
        grayLevel = (10 * grayIndex) + 8;
      in
      {
        r = grayLevel;
        g = grayLevel;
        b = grayLevel;
      };

  # Recolor a style token (hex color "#rrggbb" or xterm-256 color index
  # "16"-"255") to its closest Rosé Pine hex, leaving ANSI colors ("0"-"15",
  # "red"), modifiers ("bold", "dimmed"), and prefixes ("fg:...", "bg:...")
  # unchanged for Kitty to render
  recolorStyleTokenToRosePine =
    token:
    let
      # Remove fg: or bg: prefix from token
      prefix =
        if lib.hasPrefix "fg:" token then
          "fg:"
        else if lib.hasPrefix "bg:" token then
          "bg:"
        else
          "";
      rawToken = lib.removePrefix prefix token;

      recoloredToken =
        # Convert hex color
        if lib.hasPrefix "#" rawToken && builtins.stringLength rawToken == 7 then
          convertHexToRosePineHex rawToken

        # Convert xterm-256 color
        else if builtins.match "[0-9]+" rawToken != null then
          let
            rgb = convertXterm256ToRgb (lib.toInt rawToken);
          in
          # Keep ANSI color as is
          if rgb == null then
            rawToken
          # Convert non-ANSI color
          else
            convertRgbToRosePineHex rgb

        # Keep modifiers and ANSI colors as is
        else
          rawToken;
    in
    "${prefix}${recoloredToken}";
in
{
  inherit
    palette
    convertHexToRgba
    convertHexToRosePineHex
    recolorStyleTokenToRosePine
    ;
}
