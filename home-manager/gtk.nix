{
  pkgs,
  inputs,
  ...
}:
let
  rose-pine-gtk = pkgs.runCommand "rose-pine-gtk" { } ''
    mkdir -p $out/share/themes/rose-pine-gtk/gtk-4.0
    cp -r --no-preserve=mode ${inputs.rose-pine-gtk}/gtk3/rose-pine-gtk/* $out/share/themes/rose-pine-gtk/
    cp ${inputs.rose-pine-gtk}/gtk4/rose-pine.css $out/share/themes/rose-pine-gtk/gtk-4.0/gtk.css
  '';

  rose-pine-icons = pkgs.runCommand "rose-pine-icons" { } ''
    mkdir -p $out/share/icons/rose-pine-icons
    cp -r --no-preserve=mode ${inputs.rose-pine-gtk}/icons/rose-pine-icons/* $out/share/icons/rose-pine-icons/
  '';
in
{
  gtk = {
    enable = true;
    theme = {
      name = "rose-pine-gtk";
      package = rose-pine-gtk;
    };
    iconTheme = {
      name = "rose-pine-icons";
      package = rose-pine-icons;
    };
  };
}
