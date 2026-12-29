# KDE Plasma 6 (Wayland) + SDDM.
#
# Fix 1 — monitores com taxas diferentes (165Hz + 144Hz) travando "a 1Hz",
# principalmente na tela de login:
#   * O SDDM roda em Wayland com o próprio KWin (e não em X11, que sincroniza
#     tudo por um monitor só e é o pior caso com taxas misturadas).
#   * O SDDM não lê a sua config de monitores: sobe com os modos padrão de cada
#     tela (VRR automático, modo "preferido" do EDID...). Por isso o arquivo
#     ~/.config/kwinoutputconfig.json (gerado quando você ajusta os monitores
#     em Configurações > Tela) é copiado para o home do SDDM a cada boot, e o
#     login passa a usar exatamente os mesmos modos/taxas/VRR da sua sessão.
#   * Se continuar travando: em Configurações > Tela, coloque "Adaptive Sync"
#     em "Nunca" nos dois monitores e/ou teste o de 165Hz em 120Hz
#     (relato de RX 9070 + taxas misturadas resolvido assim).
{ inputs, pkgs, ... }:
{
  imports = [ ./skwd-wall.nix ];

  services.desktopManager.plasma6.enable = true;

  services.displayManager.sddm = {
    enable = true;
    wayland = {
      enable = true;
      compositor = "kwin";
    };
  };

  services.displayManager.defaultSession = "plasma";

  # Copia (sobrescrevendo) a config de monitores do usuário para o SDDM.
  # "C+" = copia mesmo se o destino já existir; sem o arquivo de origem não faz nada.
  systemd.tmpfiles.rules = [
    "d  /var/lib/sddm/.config 0755 sddm sddm - -"
    "C+ /var/lib/sddm/.config/kwinoutputconfig.json 0644 sddm sddm - /home/gab/.config/kwinoutputconfig.json"
    "z  /var/lib/sddm/.config/kwinoutputconfig.json 0644 sddm sddm - -"
  ];

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa
    khelpcenter
  ];

  environment.systemPackages = (with pkgs.kdePackages; [
    kcalc
    partitionmanager
  ]) ++ [
    # plugin de papel de parede do Plasma (org.skwd.wall.plasma)
    inputs.skwd-wall.packages.${pkgs.stdenv.hostPlatform.system}.skwd-paper-plasma
  ];

  # No Plasma o skwd-walld controla o wallpaper/lock screen via D-Bus e procura
  # "qdbus6" ou "qdbus-qt6" no PATH; o nixpkgs só instala como "qdbus".
  systemd.user.services.skwd-walld.path = [
    (pkgs.runCommand "qdbus6" { } ''
      mkdir -p $out/bin
      ln -s ${pkgs.kdePackages.qttools}/bin/qdbus $out/bin/qdbus6
    '')
  ];

  programs.kdeconnect.enable = true;

  # Fix 3 — som some ao abrir Som > Devices na bandeja.
  # A aba liga o medidor de volume de TODAS as saídas, o que acorda a saída
  # "Game" do Astro A50; a base do headset corta a saída "Chat" (onde o som
  # toca) enquanto a Game está ativa — mesmo tocando só silêncio. Testado:
  # tocar silêncio na Game já emudece a Chat. Como só a Chat é usada, a Game
  # é desativada (o microfone do A50 não é afetado).
  services.pipewire.wireplumber.extraConfig."51-disable-a50-game" = {
    "monitor.alsa.rules" = [
      {
        matches = [ { "node.name" = "alsa_output.usb-Astro_Gaming_Astro_A50-00.stereo-game"; } ];
        actions.update-props."node.disabled" = true;
      }
    ];
  };

  # Fix 2 — tema misturado / sem ícones.
  # O ~/.config é compartilhado com as outras specialisations e o DMS/mango
  # reescreve o kdeglobals (ícones WhiteSur, estilo Darkly, cores DankMatugen)
  # com coisas que nem existem aqui. A cada ativação (boot/rebuild) da
  # specialisation KDE, força o Breeze Dark de volta: tema global, ícones,
  # estilo dos widgets e o esquema de cores inteiro. O kde-gtk-config
  # sincroniza o GTK (breeze-gtk + cores) sozinho ao iniciar a sessão.
  home-manager.users.gab = { lib, ... }: {
    home.activation.kdeForceBreezeDark = lib.hm.dag.entryAfter [ "writeBoundary" ] (
      let
        kw = "${pkgs.kdePackages.kconfig}/bin/kwriteconfig6";
        scheme = "${pkgs.kdePackages.breeze}/share/color-schemes/BreezeDark.colors";
      in ''
        cfg="$HOME/.config/kdeglobals"
        w() { run ${kw} --file "$cfg" "$@"; }

        w --group General --key ColorScheme BreezeDark
        w --group General --key ColorSchemeHash --delete
        w --group Icons   --key Theme breeze-dark
        w --group KDE     --key widgetStyle Breeze
        w --group KDE     --key LookAndFeelPackage org.kde.breezedark.desktop

        # apps KDE podem ter um esquema de cores próprio ([UiSettings] ColorScheme
        # no <app>rc, ex.: o DMS deixa o Dolphin em DankMatugenDark), que ganha do
        # global: remove o override para todos seguirem o Breeze Dark
        for rc in "$HOME"/.config/*rc; do
          if grep -q '^ColorScheme=' "$rc" 2>/dev/null; then
            run ${kw} --file "$rc" --group UiSettings --key ColorScheme --delete
          fi
        done

        # copia todos os grupos de cor do esquema (ex.: [Colors:Header][Inactive])
        group=""
        while IFS= read -r line; do
          case "$line" in
            \[*\]) group="''${line#[}"; group="''${group%]}" ;;
            *=*)
              key="''${line%%=*}"; val="''${line#*=}"
              case "$group" in Colors:*|ColorEffects:*|WM) ;; *) continue ;; esac
              case "$key" in *\[*) continue ;; esac
              args=()
              IFS=$'\x1f' read -ra parts <<< "''${group//][/$'\x1f'}"
              for g in "''${parts[@]}"; do args+=(--group "$g"); done
              w "''${args[@]}" --key "$key" "$val"
              ;;
          esac
        done < ${scheme}
      ''
    );
  };
}
