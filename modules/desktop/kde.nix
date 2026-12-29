# Fix 1 — monitors with different refresh rates (165Hz + 144Hz) stuttering at
# "1Hz", mostly on the login screen:
#   * SDDM runs on Wayland with KWin itself (not on X11, which syncs everything
#     to a single monitor and is the worst case for mixed refresh rates).
#   * SDDM does not read your monitor config: it starts with each display's
#     default modes (automatic VRR, the EDID "preferred" mode...). That is why
#     ~/.config/kwinoutputconfig.json (generated when you adjust the monitors in
#     System Settings > Display) is copied to SDDM's home on every boot, so the
#     login screen uses exactly the same modes/rates/VRR as your session.
#   * If it still stutters: in System Settings > Display, set "Adaptive Sync"
#     to "Never" on both monitors and/or try the 165Hz one at 120Hz
#     (a report of RX 9070 + mixed refresh rates was solved this way).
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

  # Copies (overwriting) the user's monitor config to SDDM.
  # "C+" = copy even if the destination exists; does nothing without the source file.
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
    inputs.skwd-wall.packages.${pkgs.stdenv.hostPlatform.system}.skwd-paper-plasma
  ];

  # On Plasma, skwd-walld controls the wallpaper/lock screen over D-Bus and looks
  # for "qdbus6" or "qdbus-qt6" in PATH; nixpkgs only installs it as "qdbus".
  systemd.user.services.skwd-walld.path = [
    (pkgs.runCommand "qdbus6" { } ''
      mkdir -p $out/bin
      ln -s ${pkgs.kdePackages.qttools}/bin/qdbus $out/bin/qdbus6
    '')
  ];

  programs.kdeconnect.enable = true;

  # Fix 2 — sound drops when opening Sound > Devices in the tray.
  # That tab turns on the volume meter for EVERY output, which wakes the Astro
  # A50's "Game" output; the headset base mutes the "Chat" output (where sound
  # plays) while Game is active, even if it only plays silence. Tested: playing
  # silence on Game is enough to mute Chat. Since only Chat is used, Game is
  # disabled (the A50 microphone is not affected).
  services.pipewire.wireplumber.extraConfig."51-disable-a50-game" = {
    "monitor.alsa.rules" = [
      {
        matches = [ { "node.name" = "alsa_output.usb-Astro_Gaming_Astro_A50-00.stereo-game"; } ];
        actions.update-props."node.disabled" = true;
      }
    ];
  };

  # Breeze Dark as the system default. Whatever you pick in System Settings goes
  # to ~/.config/kdeglobals (isolated by ./profile-isolation.nix) and overrides this.
  environment.etc."xdg/kdeglobals".text = ''
    [KDE]
    LookAndFeelPackage=org.kde.breezedark.desktop
  '';
}
