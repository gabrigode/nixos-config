# Kitty no visual Horizon (de drahenprofi/dotfiles). Módulo do home-manager:
# home-manager.users.gab.imports = [ ../../packages/horizon-themes/kitty.nix ];
# O kitty.conf original é quase todo valor padrão; aqui só o que muda.
{ ... }:
{
  programs.kitty = {
    enable = true;
    font = { name = "JetBrains Mono"; size = 10; }; # precisa de pkgs.jetbrains-mono
    settings = {
      cursor = "#cccccc";
      cursor_shape = "underline";
      wheel_scroll_multiplier = 5;
      enable_audio_bell = false;
      remember_window_size = false;
      initial_window_width = 730;
      initial_window_height = 380;
      window_padding_width = 15;
      update_check_interval = 0;

      tab_bar_edge = "top";
      tab_bar_margin_width = 10;
      tab_bar_style = "separator";
      tab_separator = "\" ┇\"";
      active_tab_foreground = "#000";
      active_tab_background = "#eee";
      inactive_tab_foreground = "#444";
      inactive_tab_background = "#999";
      tab_bar_background = "#2E303E";

      foreground = "#dddddd";
      background = "#1C1E26";
      selection_foreground = "#000000";
      selection_background = "#dddddd";
      color0 = "#1A1C23";
      color8 = "#1C1E26";
      color1 = "#F43E5C";
      color9 = "#E95379";
      color2 = "#27D796";
      color10 = "#09F7A0";
      color3 = "#F09383";
      color11 = "#FAC29A";
      color4 = "#848c9a";
      color12 = "#a1abbc";
      color5 = "#B877DB";
      color13 = "#d1a8e8";
      color6 = "#6C6F93";
      color14 = "#8689a6";
      color7 = "#dddddd";
      color15 = "#ffffff";
    };
  };
}
