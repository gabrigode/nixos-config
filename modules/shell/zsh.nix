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

    shellAliases = {
      ll = "ls -lah";
      # mantém a specialisation atual (gnome/cinnamon/...) ao rebuildar
      rebuild = "sudo nixos-rebuild switch --flake ~/nixos-config#$(hostname) $([ -f /etc/specialisation ] && echo --specialisation $(cat /etc/specialisation))";
    };

    interactiveShellInit = ''
      source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
      source ${pkgs.zsh-history-substring-search}/share/zsh-history-substring-search/zsh-history-substring-search.zsh
    '';
  };

  programs.starship.enable = true;

  users.users.gab.shell = pkgs.zsh;

  environment.systemPackages = with pkgs; [ fzf ];
}
