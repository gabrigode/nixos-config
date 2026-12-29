# Fontes usadas pelos dotfiles da elenapan (Baro, Kyok, BattleAndy, Iosevka custom,
# icomoon, Google Sans...). Não estão no nixpkgs; vêm do .zip que ela publica no
# README (https://github.com/elenapan/dotfiles#setup). Licenças variadas: uso pessoal.
{ stdenvNoCC, fetchzip }:
stdenvNoCC.mkDerivation {
  pname = "elenapan-fonts";
  version = "2025-09-07";

  src = fetchzip {
    name = "elenapan-fonts";
    url = "https://www.dropbox.com/scl/fi/fcjwlalz1zq19a05tdw0f/elenapan-dotfiles-fonts.zip?rlkey=uljkjoyi5qipi6hc9ju9ibk4o&st=zwqrvroc&dl=1";
    extension = "zip";
    stripRoot = false;
    hash = "sha256-BLWf3Z4nO1Na8As2bhhO2bI3bqayirCh1aQOeup49bE=";
  };

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/fonts/elenapan
    find . -type f \( -iname '*.ttf' -o -iname '*.otf' \) -exec install -m444 -t $out/share/fonts/elenapan {} +
    runHook postInstall
  '';
}
