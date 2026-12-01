{
  pkgs,
  ...
}:
{
  programs.yazi = {
    enable = true;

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

    plugins = {
      inherit (pkgs.yaziPlugins) smart-enter;
    };
  };
}
