# Isola o visual (GTK/Qt/KDE/dconf/cursor) por specialisation.
#
# Cada DE/WM escreve sozinho, em runtime, arquivos de tema no $HOME (que é o
# mesmo para todas as specialisations): o DMS reescreve kdeglobals/qt6ct, o KDE
# reescreve gtk-3.0/settings.ini, GNOME/Cinnamon gravam o tema no dconf, etc.
# Resultado: um sobrescreve o outro.
#
# Aqui cada specialisation tem um "perfil" em ~/.local/state/desktop-profiles/<nome>/.
# No boot (ativação do home-manager), se o desktop mudou desde a última vez:
#   1. os arquivos de visual atuais são guardados no perfil do desktop anterior;
#   2. os do perfil do desktop atual são restaurados. Na primeira vez que um
#      desktop é usado, o perfil dele nasce como cópia do anterior.
# Só os caminhos listados em `paths` trocam; todo o resto do $HOME é compartilhado.
# Symlinks para o /nix/store (gerenciados pelo home-manager) não são guardados:
# o próprio home-manager recria os da specialisation ativa.
#
# Se você trocar de specialisation com `nixos-rebuild switch --specialisation`
# estando logado, a troca de perfil fica para o próximo boot (mexer nesses
# arquivos com a sessão aberta corromperia o dconf/kdeglobals em uso).
{ config, lib, pkgs, ... }:
let
  cfg = config.desktop;

  # relativos ao $HOME
  paths = [
    # GTK
    ".config/gtk-3.0/settings.ini"
    ".config/gtk-3.0/gtk.css"
    ".config/gtk-3.0/colors.css"
    ".config/gtk-3.0/dank-colors.css"
    ".config/gtk-4.0/settings.ini"
    ".config/gtk-4.0/gtk.css"
    ".config/gtk-4.0/colors.css"
    ".config/gtk-4.0/dank-colors.css"
    ".config/gtkrc"
    ".config/gtkrc-2.0"
    ".gtkrc-2.0"
    ".config/xsettingsd"
    # dconf/gsettings (tema GTK no Wayland, GNOME, Cinnamon...)
    ".config/dconf/user"
    # Qt / KDE
    ".config/kdeglobals"
    ".config/qt5ct"
    ".config/qt6ct"
    ".config/Kvantum"
    # cursor
    ".icons/default"
  ];

  swap = pkgs.writeShellScript "desktop-profile-swap" ''
    set -euo pipefail
    name="$1"
    state="''${XDG_STATE_HOME:-$HOME/.local/state}/desktop-profiles"
    paths=(${lib.escapeShellArgs paths})

    mkdir -p "$state"
    active="$(cat "$state/active" 2>/dev/null || true)"

    if [ -z "$active" ]; then
      # primeira vez: os arquivos atuais passam a ser do desktop atual
      echo "$name" > "$state/active"
      echo "desktop-profiles: perfil inicial = $name"
      exit 0
    fi
    [ "$active" = "$name" ] && exit 0

    if [ -n "$(${pkgs.systemd}/bin/loginctl show-user "$USER" -p Sessions --value 2>/dev/null || true)" ]; then
      echo "desktop-profiles: sessão aberta; troca $active -> $name fica para o próximo boot" >&2
      exit 0
    fi

    echo "desktop-profiles: $active -> $name"
    first_use=0
    [ -d "$state/$name" ] || first_use=1

    # 1. guarda o visual do desktop anterior
    for p in "''${paths[@]}"; do
      src="$HOME/$p"; dst="$state/$active/$p"
      [ -e "$src" ] || [ -L "$src" ] || continue
      if [ -L "$src" ] && [[ "$(readlink "$src")" == /nix/store/* ]]; then
        continue # gerenciado pelo home-manager
      fi
      rm -rf "$dst"
      mkdir -p "$(dirname "$dst")"
      mv "$src" "$dst"
      [ -d "$dst" ] && find "$dst" -lname '/nix/store/*' -delete
    done

    # primeira vez neste desktop: começa como cópia do anterior (o dconf também
    # guarda configurações de apps, não só tema) e diverge a partir daí
    if [ "$first_use" = 1 ]; then
      mkdir -p "$state/$active"
      cp -a "$state/$active" "$state/$name"
    fi

    # 2. restaura o visual do desktop atual
    for p in "''${paths[@]}"; do
      src="$state/$name/$p"; dst="$HOME/$p"
      [ -e "$src" ] || [ -L "$src" ] || continue
      if [ -e "$dst" ] || [ -L "$dst" ]; then
        continue # já existe (ex.: gerenciado pelo home-manager): não pisa
      fi
      mkdir -p "$(dirname "$dst")"
      mv "$src" "$dst"
    done

    echo "$name" > "$state/active"
  '';
in
{
  options.desktop.profile = lib.mkOption {
    type = lib.types.str;
    description = "Nome do desktop/specialisation ativo (perfil de visual).";
  };

  config = {
    environment.etc."specialisation".text = cfg.profile;

    home-manager.users.gab = { lib, ... }: {
      # antes do home-manager checar/criar os links dele
      home.activation.desktopProfileSwap = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
        if [ -z "''${DRY_RUN:-}" ]; then
          ${swap} ${lib.escapeShellArg cfg.profile}
        fi
      '';
    };
  };
}
