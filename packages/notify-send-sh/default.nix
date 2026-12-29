# notify-send.sh (wrapper do notify-send com -R/-s para substituir/fechar
# notificações). Usado pelos scripts do sway/eww da elenapan; não está no nixpkgs.
{ stdenvNoCC, fetchFromGitHub, makeWrapper, lib, bash, glib, coreutils, gnused }:
stdenvNoCC.mkDerivation {
  pname = "notify-send.sh";
  version = "1.2-unstable-2022-03-03";

  src = fetchFromGitHub {
    owner = "vlevit";
    repo = "notify-send.sh";
    rev = "2bac09be65e6007c77e82710bfd9c22189d731d8";
    hash = "sha256-p0Q+aYJb8OqmZiQGf95/aUMHWA7QF52epNFWki3ekXg=";
  };

  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [ bash ];

  installPhase = ''
    runHook preInstall
    install -Dm755 notify-send.sh notify-action.sh -t $out/bin
    for f in $out/bin/*; do
      wrapProgram $f --prefix PATH : ${lib.makeBinPath [ glib coreutils gnused ]}
    done
    runHook postInstall
  '';

  meta.mainProgram = "notify-send.sh";
}
