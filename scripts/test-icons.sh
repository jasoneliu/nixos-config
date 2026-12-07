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
' | xargs -d '\n' touch

# Create Starship files from detect_files and detect_extensions
query_starship '
  builtins.filter (x: !(pkgs.lib.hasPrefix "!" x)) (
    (pkgs.lib.concatMap (p: p.default.detect_files or []) props)
    ++ map (ext: "starship." + ext) (
      pkgs.lib.concatMap (p: p.default.detect_extensions or []) props
    )
  )
' | xargs -r -d '\n' touch

# Create Yazi special filesystem statse from [icon.conds]
touch executable-file && chmod +x executable-file   # Executable file (exec)
ln -s does-not-exist orphan-symlink                 # Broken symlink (orphan)
ln -s executable-file valid-symlink                 # Working symlink (link)
mkdir -m 1777 sticky-dir                            # Sticky directory (sticky)
mkfifo named-pipe.fifo                              # Named pipe (fifo)
