#!/usr/bin/env bash
# Generate a test directory populated with sample files and folders to preview
# Yazi and Starship icons in the Rosé Pine theme.

YAZI_THEME="${XDG_CONFIG_HOME:-$HOME/.config}/yazi/theme.toml"
TEST_DIR="/tmp/test-icons"

rm -rf "$TEST_DIR"
mkdir -p "$TEST_DIR"

cd "$TEST_DIR"

# Evaluate a Nix expression against Yazi's generated theme.toml
query_yazi() {
  nix eval --raw --impure --expr "
    let t = builtins.fromTOML (builtins.readFile \"$YAZI_THEME\");
    in builtins.concatStringsSep \"\n\" ($1)
  "
}

# Evaluate a Nix expression against Starship's JSON config schema
query_starship() {
  nix eval --raw --impure --expr "
    let
      pkgs = import <nixpkgs> {};
      schemaPath = \"\${pkgs.starship}/share/starship/config-schema.json\";
      schema = builtins.fromJSON (builtins.readFile schemaPath);
      props = builtins.attrValues schema.properties;
    in
    builtins.concatStringsSep \"\n\" ($1)
  "
}

# Create Yazi directories from [icon.dirs], plus a generic fallback folder
query_yazi 'map (x: x.name) t.icon.dirs ++ [ "generic-folder" ]' |
  xargs -d '\n' mkdir -p

# Create Starship directories from detect_folders
query_starship '
  builtins.filter (x: !(pkgs.lib.hasPrefix "!" x)) (
    pkgs.lib.concatMap (p: p.default.detect_folders or []) props
  )
' | xargs -r -d '\n' mkdir -p

# Create Yazi files from [icon.files] and [icon.exts], plus a plain fallback
# file
query_yazi '
  map (x: x.name) t.icon.files
  ++ map (x: "sample." + x.name) t.icon.exts
  ++ [ "no-extension-file" ]
' | xargs -d '\n' sh -c 'printf " " | tee "$@" >/dev/null 2>&1' _

# Create Starship files from detect_files and detect_extensions
query_starship '
  builtins.filter (x: !(pkgs.lib.hasPrefix "!" x)) (
    (pkgs.lib.concatMap (p: p.default.detect_files or []) props)
    ++ map (ext: "starship." + ext) (
      pkgs.lib.concatMap (p: p.default.detect_extensions or []) props
    )
  )
' | xargs -d '\n' sh -c 'printf " " | tee "$@" >/dev/null 2>&1' _

# Create Yazi special filesystem states from [icon.conds]
touch executable-file && chmod +x executable-file   # Executable file (exec)
ln -s does-not-exist orphan-symlink                 # Broken symlink (orphan)
ln -s executable-file valid-symlink                 # Working symlink (link)
mkdir -m 1777 sticky-dir                            # Sticky directory (sticky)
mkfifo named-pipe.fifo                              # Named pipe (fifo)

# Create files with file signatures to test Yazi's [filetype] MIME rules
printf '\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR' > mime-image.png      # Image
printf '\xff\xfb\x90\x00' > mime-audio.mp3                         # Audio
printf '\x00\x00\x00\x18ftypmp42' > mime-video.mp4                 # Video
{ printf 'PK\x05\x06'; head -c 18 /dev/zero; } > mime-archive.zip  # Archive
printf '%%PDF-1.4\n' > mime-document.pdf                           # Document
touch mime-empty-file                                              # Empty
