# Unholy Claude workaround for multiple DE/WM configs

# Isolates the look (GTK/Qt/KDE/dconf/cursor) per specialisation.
#
# Each DE/WM writes theme files to $HOME on its own at runtime, and $HOME is the
# same for every specialisation: DMS rewrites kdeglobals/qt6ct, KDE rewrites
# gtk-3.0/settings.ini, GNOME/Cinnamon store the theme in dconf, etc.
# The result is that they overwrite each other.
#
# Here each specialisation has a "profile" in ~/.local/state/desktop-profiles/<name>/.
# At boot (home-manager activation), if the desktop changed since last time:
#   1. the current look files are saved to the previous desktop's profile;
#   2. the current desktop's files are restored. The first time a desktop is
#      used it has no profile: it starts clean, with its own defaults.
# Only the paths listed in `paths` are swapped; the rest of $HOME is shared.
# Symlinks into /nix/store (managed by home-manager) are not saved:
# home-manager itself recreates the ones for the active specialisation.
#
# If you change specialisation with `nixos-rebuild switch --specialisation`
# while logged in, the profile swap waits until the next boot (touching these
# files with the session open would corrupt the dconf/kdeglobals in use).
{ config, lib, pkgs, ... }:
let
  cfg = config.desktop;

  # theme files inside gtk-3.0 and gtk-4.0. Not the whole directory, because
  # gtk-3.0/bookmarks (file manager bookmarks) is shared.
  gtkFiles = [
    "settings.ini"
    "gtk.css"
    "gtk-dark.css"
    # kde-gtk-config
    "colors.css"
    "window_decorations.css"
    "adwaita_colors.css"
    "assets"
    # DMS
    "dank-colors.css"
    "gtk.css.dms-backup"
    "gtk-theme.dms-backup"
    "icon-theme.dms-backup"
    # Noctalia
    "noctalia.css"
    "noctalia-extensions"
  ];

  # relative to $HOME
  paths = lib.concatMap (dir: map (file: ".config/${dir}/${file}") gtkFiles) [ "gtk-3.0" "gtk-4.0" ] ++ [
    # GTK
    ".config/gtkrc"
    ".config/gtkrc-2.0"
    ".gtkrc-2.0"
    ".config/xsettingsd"
    # adw-gtk3 copies recolored by DMS
    ".local/share/themes/adw-gtk3"
    ".local/share/themes/adw-gtk3-dark"
    # dconf/gsettings (GTK theme on Wayland, GNOME, Cinnamon...)
    ".config/dconf/user"
    # Qt / KDE
    ".config/kdeglobals"
    ".config/dolphinrc" # has its own color scheme, which overrides kdeglobals
    ".config/qt5ct"
    ".config/qt6ct"
    ".config/Kvantum"
    # XFCE (GTK/icon/cursor theme via xfsettingsd)
    ".config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml"
    # default/preferred apps ("Open with", browser, file manager...)
    ".config/mimeapps.list"
    ".local/share/applications/mimeapps.list" # legacy location, still written by some apps
    # cursor
    ".icons/default"
    ".Xresources"
  ];

  swap = pkgs.writeShellScript "desktop-profile-swap" ''
    set -euo pipefail
    name="$1"
    state="''${XDG_STATE_HOME:-$HOME/.local/state}/desktop-profiles"
    paths=(${lib.escapeShellArgs paths})

    mkdir -p "$state"
    active="$(cat "$state/active" 2>/dev/null || true)"

    if [ -z "$active" ]; then
      # first run: the current files now belong to the current desktop
      echo "$name" > "$state/active"
      echo "desktop-profiles: initial profile = $name"
      exit 0
    fi

    # bring back whatever is saved in the current desktop's profile
    restore() {
      for p in "''${paths[@]}"; do
        src="$state/$name/$p"; dst="$HOME/$p"
        [ -e "$src" ] || [ -L "$src" ] || continue
        if [ -e "$dst" ] || [ -L "$dst" ]; then
          continue # already exists: leave it alone
        fi
        mkdir -p "$(dirname "$dst")"
        mv "$src" "$dst"
      done
    }

    if [ "$active" = "$name" ]; then
      restore # usually a no-op; finishes an interrupted swap
      exit 0
    fi

    if [ -n "$(${pkgs.systemd}/bin/loginctl show-user "$USER" -p Sessions --value 2>/dev/null || true)" ]; then
      echo "desktop-profiles: session open; $active -> $name swap deferred to next boot" >&2
      exit 0
    fi

    echo "desktop-profiles: $active -> $name"

    # 1. save the previous desktop's look
    for p in "''${paths[@]}"; do
      src="$HOME/$p"; dst="$state/$active/$p"
      [ -e "$src" ] || [ -L "$src" ] || continue
      if [ -L "$src" ] && [[ "$(readlink "$src")" == /nix/store/* ]]; then
        rm "$src" # from home-manager, which recreates the current specialisation's links
        continue
      fi
      rm -rf "$dst"
      mkdir -p "$(dirname "$dst")"
      mv "$src" "$dst"
      if [ -d "$dst" ]; then find "$dst" -lname '/nix/store/*' -delete; fi
    done

    # mark before restoring: if this is interrupted, the next boot won't save
    # this desktop's files into the previous one's profile
    echo "$name" > "$state/active"

    # 2. restore the current desktop's look
    restore
  '';
in
{
  options.desktop.profile = lib.mkOption {
    type = lib.types.str;
    description = "Name of the active desktop/specialisation (look profile).";
  };

  config = {
    environment.etc."specialisation".text = cfg.profile;

    home-manager.users.gab = { lib, ... }: {
      # before home-manager checks/creates its own links
      home.activation.desktopProfileSwap = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
        if [ -z "''${DRY_RUN:-}" ]; then
          ${swap} ${lib.escapeShellArg cfg.profile}
        fi
      '';
    };
  };
}
