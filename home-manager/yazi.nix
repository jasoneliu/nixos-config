{
  lib,
  pkgs,
  ...
}:

let
  rosePine = import ../lib/rose-pine.nix { inherit lib; };

  defaultTheme = lib.importTOML "${pkgs.yazi-unwrapped.srcs.code_src}/yazi-config/preset/theme-dark.toml";

  # Remap the fg color of each icon rule to the closest Rosé Pine hex
  recolorIconRules = map (
    iconRule:
    iconRule
    // lib.optionalAttrs (iconRule ? fg) {
      fg = rosePine.convertHexToRosePineHex iconRule.fg;
    }
  );
in
{
  programs.yazi = {
    enable = true;

    plugins = {
      inherit (pkgs.yaziPlugins) smart-enter;
    };

    # Add an extra space between file icons and file names
    initLua = ''
      local old_icon = Entity.icon
      function Entity:icon()
      	return ui.Line({ old_icon(self), " " })
      end
    '';

    keymap = {
      mgr.prepend_keymap = [
        # Map gc to go to ~/nixos-config instead of ~/.config
        {
          on = [
            "g"
            "c"
          ];
          run = "cd ~/nixos-config";
          desc = "Go to ~/nixos-config";
        }

        # Map gp to go to ~/Pictures
        {
          on = [
            "g"
            "p"
          ];
          run = "cd ~/Pictures";
          desc = "Go to ~/Pictures";
        }

        # Map gs to go to ~/Pictures/Screenshots
        {
          on = [
            "g"
            "s"
          ];
          run = "cd ~/Pictures/Screenshots";
          desc = "Go to ~/Pictures/Screenshots";
        }

        # Map right arrow to smart enter
        {
          on = "<Right>";
          run = "plugin smart-enter";
          desc = "Enter the child directory, or open the file";
        }
      ];
    };

    theme = {
      # Recolor icons to use Rosé Pine theme
      icon = {
        dirs = recolorIconRules defaultTheme.icon.dirs;
        files = recolorIconRules defaultTheme.icon.files;
        exts = recolorIconRules defaultTheme.icon.exts;
        conds = recolorIconRules defaultTheme.icon.conds;
      };
    };
  };
}
