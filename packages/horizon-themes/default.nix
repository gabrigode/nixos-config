# Tema GTK Arc-Horizon e ícones Papirus-Horizon (de drahenprofi/dotfiles), guardados
# para reaproveitar em outra DE/WM. Só links: os ícones são ~137 MB e já estão
# na store por causa do input `horizon-dotfiles`.
# Uso: horizon-themes = pkgs.callPackage ../../packages/horizon-themes { inherit inputs; };
# Paleta do kitty no mesmo estilo: ./kitty.nix (módulo do home-manager).
{ runCommand, inputs }:
runCommand "horizon-themes" { } ''
  icons=${inputs.horizon-dotfiles}/.icons/Papirus-Horizon
  target=$out/share/icons/Papirus-Horizon

  mkdir -p $out/share/themes $target
  ln -s ${inputs.horizon-dotfiles}/.themes/Arc-Horizon $out/share/themes/Arc-Horizon

  for dir in $icons/*/; do
    ln -s "''${dir%/}" $target/
  done

  # o que faltar nesse Papirus (mais antigo) cai no Papirus atual
  sed 's/^Inherits=.*/Inherits=Papirus-Dark,Adwaita,hicolor/' $icons/index.theme > $target/index.theme
''
