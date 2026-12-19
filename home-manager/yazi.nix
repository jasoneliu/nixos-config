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
    theme = with rosePine.palette; {
      app = {
        overall = {
          bg = base;
        };
      };

      mgr = {
        cwd = {
          fg = foam;
        };

        # Find
        find_keyword = {
          fg = gold;
          bold = true;
          italic = true;
          underline = true;
        };
        find_position = {
          fg = iris;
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
          fg = pine;
          bg = pine;
        };
        marker_cut = {
          fg = love;
          bg = love;
        };
        marker_marked = {
          fg = rose;
          bg = rose;
        };
        marker_selected = {
          fg = gold;
          bg = gold;
        };

        # Count
        count_copied = {
          fg = text;
          bg = pine;
        };
        count_cut = {
          fg = text;
          bg = love;
        };
        count_selected = {
          fg = base;
          bg = gold;
        };

        # Border
        border_style = {
          fg = highlightHigh;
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
          fg = text;
          bg = pine;
          bold = true;
        };
        inactive = {
          fg = pine;
          bg = text;
        };
      };

      mode = {
        normal_main = {
          fg = base;
          bg = foam;
          bold = true;
        };
        normal_alt = {
          fg = base;
          bg = text;
          bold = true;
        };

        # Select mode
        select_main = {
          fg = base;
          bg = love;
          bold = true;
        };
        select_alt = {
          fg = base;
          bg = text;
          bold = true;
        };

        # Unset mode
        unset_main = {
          fg = base;
          bg = love;
          bold = true;
        };
        unset_alt = {
          fg = base;
          bg = text;
          bold = true;
        };
      };

      status = {
        overall = {
          bg = base;
        };

        # Permissions
        perm_type = {
          fg = iris;
        };
        perm_read = {
          fg = gold;
        };
        perm_write = {
          fg = love;
        };
        perm_exec = {
          fg = foam;
        };

        # Progress
        progress_label = {
          fg = text;
          bold = true;
        };
        progress_normal = {
          fg = pine;
          bg = highlightLow;
        };
      };

      which = {
        mask = {
          bg = surface;
        };
        cand = {
          fg = foam;
        };
        rest = {
          fg = muted;
        };
        desc = {
          fg = gold;
        };
        separator_style = {
          fg = muted;
        };
      };

      confirm = {
        border = {
          fg = highlightHigh;
        };
        title = {
          fg = love;
          bold = true;
        };
        body = {
          fg = text;
        };
        list = {
          fg = text;
        };
        btn_yes = {
          fg = base;
          bg = pine;
          bold = true;
        };
        btn_no = {
          fg = base;
          bg = text;
          bold = true;
        };
        btn_labels = [
          "  [y]es  "
          "  (n)o  "
        ];
      };

      spot = {
        border = {
          fg = highlightHigh;
        };
        title = {
          fg = foam;
          bold = true;
        };

        # Table
        tbl_col = {
          fg = foam;
        };
        tbl_cell = {
          fg = base;
          bg = gold;
          bold = true;
        };
      };

      notify = {
        title_info = {
          fg = pine;
        };
        title_warn = {
          fg = gold;
        };
        title_error = {
          fg = love;
        };
      };

      pick = {
        border = {
          fg = pine;
        };
        active = {
          fg = iris;
          bold = true;
        };
        inactive = {
          fg = subtle;
        };
      };

      input = {
        border = {
          fg = pine;
        };
        title = {
          bold = true;
        };
        value = {
          fg = text;
        };
      };

      cmp = {
        border = {
          fg = pine;
        };
        active = {
          bg = text;
          fg = base;
          bold = true;
        };
        inactive = {
          fg = subtle;
        };

        # Icons
        icon_folder = "";
      };

      tasks = {
        border = {
          fg = pine;
        };
        title = {
          bold = true;
        };
        hovered = {
          fg = iris;
          bold = true;
          reversed = true;
        };
      };

      help = {
        on = {
          fg = foam;
        };
        run = {
          fg = iris;
        };
        desc = {
          fg = gold;
        };
        footer = {
          fg = base;
          bg = text;
        };
      };

      filetype = {
        rules = [
          # Images
          {
            mime = "**/image/*";
            fg = iris;
          }

          # Media
          {
            mime = "**/{audio,video}/*";
            fg = gold;
          }

          # Archives
          {
            mime = "**/application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}";
            fg = love;
          }

          # Documents
          {
            mime = "**/application/{pdf,doc,rtf}";
            fg = rose;
          }

          # Empty files
          {
            mime = "inode/empty";
            fg = love;
          }

          # Special file
          {
            url = "*";
            is = "orphan";
            fg = base;
            bg = love;
          }
          {
            url = "*";
            is = "exec";
            fg = foam;
          }

          # Dummy file
          {
            url = "*";
            is = "dummy";
            fg = base;
            bg = love;
          }
          {
            url = "*/";
            is = "dummy";
            fg = base;
            bg = love;
          }

          # Fallback
          {
            url = "*/";
            fg = text;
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
