{ pkgs, ... }:
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;

    shellInit = ''
      zsh-newuser-install() { :; }
    '';

    ohMyZsh = {
      enable = true;
      plugins = [ "git" "sudo" "z" ];
      theme = "";
    };

    shellAliases.ll = "ls -lah";

    interactiveShellInit = ''
      source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
      source ${pkgs.zsh-history-substring-search}/share/zsh-history-substring-search/zsh-history-substring-search.zsh

      rebuild() {
        local sys=/nix/var/nix/profiles/system
        local name="$(cat /etc/specialisation 2>/dev/null)"
        sudo nixos-rebuild boot --flake "$HOME/nixos-config#$(hostname)" || return
        [[ -n $name && -d $sys/specialisation/$name ]] && sys+=/specialisation/$name
        sudo $sys/bin/switch-to-configuration test
      }
    '';
  };

  programs.starship.enable = true;

  users.users.gab.shell = pkgs.zsh;

  environment.systemPackages = with pkgs; [ fzf lazygit ];
}
