{
  lib,
  pkgs,
  self,
  ...
}:

let
  rosePine = import (self + "/lib/rose-pine.nix") { inherit lib; };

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
      inherit (pkgs.yaziPlugins) full-border smart-enter starship;
    };

    initLua = ''
      -- Add full border
      require("full-border"):setup()

      -- Integrate Starship prompt
      require("starship"):setup()

      -- Add an extra space between file icons and file names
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

    # Theme based on https://github.com/rose-pine/yazi/blob/main/flavors/rose-pine.yazi/flavor.toml
    theme = {
      app = {
        overall = {
          bg = rosePine.palette.base;
        };
      };

      mgr = {
        cwd = {
          fg = rosePine.palette.foam;
        };

        # Find
        find_keyword = {
          fg = rosePine.palette.gold;
          bold = true;
          italic = true;
          underline = true;
        };
        find_position = {
          fg = rosePine.palette.iris;
          bg = "reset";
          bold = true;
          italic = true;
        };

        # Symlink
        symlink_target = {
          italic = true;
        };

        # Marker
        marker_copied = {
          fg = rosePine.palette.pine;
          bg = rosePine.palette.pine;
        };
        marker_cut = {
          fg = rosePine.palette.love;
          bg = rosePine.palette.love;
        };
        marker_marked = {
          fg = rosePine.palette.rose;
          bg = rosePine.palette.rose;
        };
        marker_selected = {
          fg = rosePine.palette.gold;
          bg = rosePine.palette.gold;
        };

        # Count
        count_copied = {
          fg = rosePine.palette.text;
          bg = rosePine.palette.pine;
        };
        count_cut = {
          fg = rosePine.palette.text;
          bg = rosePine.palette.love;
        };
        count_selected = {
          fg = rosePine.palette.base;
          bg = rosePine.palette.gold;
        };

        # Border
        border_style = {
          fg = rosePine.palette.highlightHigh;
        };
      };

      indicator = {
        current = {
          bold = true;
          reversed = true;
        };

        preview = {
          reversed = true;
        };
      };

      tabs = {
        active = {
          fg = rosePine.palette.text;
          bg = rosePine.palette.pine;
          bold = true;
        };
        inactive = {
          fg = rosePine.palette.pine;
          bg = rosePine.palette.text;
        };
      };

      mode = {
        normal_main = {
          fg = rosePine.palette.base;
          bg = rosePine.palette.foam;
          bold = true;
        };
        normal_alt = {
          fg = rosePine.palette.base;
          bg = rosePine.palette.text;
          bold = true;
        };

        # Select mode
        select_main = {
          fg = rosePine.palette.base;
          bg = rosePine.palette.love;
          bold = true;
        };
        select_alt = {
          fg = rosePine.palette.base;
          bg = rosePine.palette.text;
          bold = true;
        };

        # Unset mode
        unset_main = {
          fg = rosePine.palette.base;
          bg = rosePine.palette.love;
          bold = true;
        };
        unset_alt = {
          fg = rosePine.palette.base;
          bg = rosePine.palette.text;
          bold = true;
        };
      };

      status = {
        overall = {
          bg = rosePine.palette.base;
        };

        # Permissions
        perm_type = {
          fg = rosePine.palette.iris;
        };
        perm_read = {
          fg = rosePine.palette.gold;
        };
        perm_write = {
          fg = rosePine.palette.love;
        };
        perm_exec = {
          fg = rosePine.palette.foam;
        };

        # Progress
        progress_label = {
          fg = rosePine.palette.text;
          bold = true;
        };
        progress_normal = {
          fg = rosePine.palette.pine;
          bg = rosePine.palette.highlightLow;
        };
      };

      which = {
        mask = {
          bg = rosePine.palette.surface;
        };
        cand = {
          fg = rosePine.palette.foam;
        };
        rest = {
          fg = rosePine.palette.muted;
        };
        desc = {
          fg = rosePine.palette.gold;
        };
        separator_style = {
          fg = rosePine.palette.muted;
        };
      };

      confirm = {
        border = {
          fg = rosePine.palette.highlightHigh;
        };
        title = {
          fg = rosePine.palette.love;
          bold = true;
        };
        body = {
          fg = rosePine.palette.text;
        };
        list = {
          fg = rosePine.palette.text;
        };
        btn_yes = {
          fg = rosePine.palette.base;
          bg = rosePine.palette.pine;
          bold = true;
        };
        btn_no = {
          fg = rosePine.palette.base;
          bg = rosePine.palette.text;
          bold = true;
        };
        btn_labels = [
          "  [y]es  "
          "  (n)o  "
        ];
      };

      spot = {
        border = {
          fg = rosePine.palette.highlightHigh;
        };
        title = {
          fg = rosePine.palette.foam;
          bold = true;
        };

        # Table
        tbl_col = {
          fg = rosePine.palette.foam;
        };
        tbl_cell = {
          fg = rosePine.palette.base;
          bg = rosePine.palette.gold;
          bold = true;
        };
      };

      notify = {
        title_info = {
          fg = rosePine.palette.pine;
        };
        title_warn = {
          fg = rosePine.palette.gold;
        };
        title_error = {
          fg = rosePine.palette.love;
        };
      };

      pick = {
        border = {
          fg = rosePine.palette.pine;
        };
        active = {
          fg = rosePine.palette.iris;
          bold = true;
        };
        inactive = {
          fg = rosePine.palette.subtle;
        };
      };

      input = {
        border = {
          fg = rosePine.palette.pine;
        };
        title = {
          bold = true;
        };
        value = {
          fg = rosePine.palette.text;
        };
      };

      cmp = {
        border = {
          fg = rosePine.palette.pine;
        };
        active = {
          bg = rosePine.palette.text;
          fg = rosePine.palette.base;
          bold = true;
        };
        inactive = {
          fg = rosePine.palette.subtle;
        };

        # Icons
        icon_folder = "";
      };

      tasks = {
        border = {
          fg = rosePine.palette.pine;
        };
        title = {
          bold = true;
        };
        hovered = {
          fg = rosePine.palette.iris;
          bold = true;
          reversed = true;
        };
      };

      help = {
        on = {
          fg = rosePine.palette.foam;
        };
        run = {
          fg = rosePine.palette.iris;
        };
        desc = {
          fg = rosePine.palette.gold;
        };
        footer = {
          fg = rosePine.palette.base;
          bg = rosePine.palette.text;
        };
      };

      filetype = {
        rules = [
          # Images
          {
            mime = "**/image/*";
            fg = rosePine.palette.iris;
          }

          # Media
          {
            mime = "**/{audio,video}/*";
            fg = rosePine.palette.gold;
          }

          # Archives
          {
            mime = "**/application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}";
            fg = rosePine.palette.love;
          }

          # Documents
          {
            mime = "**/application/{pdf,doc,rtf}";
            fg = rosePine.palette.rose;
          }

          # Empty files
          {
            mime = "inode/empty";
            fg = rosePine.palette.love;
          }

          # Special file
          {
            url = "*";
            is = "orphan";
            fg = rosePine.palette.base;
            bg = rosePine.palette.love;
          }
          {
            url = "*";
            is = "exec";
            fg = rosePine.palette.foam;
          }

          # Dummy file
          {
            url = "*";
            is = "dummy";
            fg = rosePine.palette.base;
            bg = rosePine.palette.love;
          }
          {
            url = "*/";
            is = "dummy";
            fg = rosePine.palette.base;
            bg = rosePine.palette.love;
          }

          # Fallback
          {
            url = "*/";
            fg = rosePine.palette.text;
          }
        ];
      };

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
