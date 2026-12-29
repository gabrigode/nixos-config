{ pkgs, ... }:

let
  pname = "nexus-launcher";
  version = "0.6.4";

  src = pkgs.fetchurl {
    url = "https://github.com/domsvoboda/nexus-launcher/releases/download/native-v${version}/Nexus-x86_64.AppImage";
    hash = "sha256-bps6wGOVHiqB3GooUteCiEh7U4P11Qs6YQ6ZvwXxBus=";
  };

  contents = pkgs.appimageTools.extract { inherit pname version src; };

  firefoxLogin = pkgs.writeText "nexus-firefox" ''
    #!/bin/sh
    exec ${pkgs.firefox}/bin/firefox "$@"
  '';

  nexus-launcher = pkgs.appimageTools.wrapType2 {
    inherit pname version src;

    multiArch = true;
    extraPkgs = p: [ p.python3 ];

    extraPreBwrapCmds = ''
      exec 9< ${firefoxLogin}
    '';
    extraBwrapArgs = [
      "--tmpfs /home"
      ''--bind "$HOME" "$HOME"''
      "--tmpfs /opt"
      "--perms 0755 --ro-bind-data 9 /opt/firefox/firefox"
    ];

    extraInstallCommands = ''
      install -Dm444 ${contents}/org.xodusgaming.nexus.desktop -t $out/share/applications
      substituteInPlace $out/share/applications/org.xodusgaming.nexus.desktop \
        --replace-fail 'Exec=nexus' 'Exec=nexus-launcher'
      install -Dm444 ${contents}/org.xodusgaming.nexus.png \
        -t $out/share/icons/hicolor/512x512/apps
    '';
  };
in
{
  environment.systemPackages = [ nexus-launcher ];
}
