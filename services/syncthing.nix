{ ... }:
{
  services.syncthing = {
    enable = true;
    user = "gab";
    group = "users";
    dataDir = "/home/gab";
    openDefaultPorts = true;

    settings = {
      devices.steamdeck.id = "YNRMIYW-JYJEMNR-UKKM2WP-4U65WIE-2UEKRQN-MNYC5KJ-X4AQ4NE-WXMTDQQ";

      folders.retrodeck = {
        path = "/mnt/games/retrodeck";
        devices = [ "steamdeck" ];
        versioning = {
          type = "simple";
          params = { keep = "10"; cleanoutDays = "30"; };
        };
        ignorePatterns = [
          "/logs"
          "/bios/cemu/usr/save"
          "/bios/pico-8/{carts,cdata}"
          "/bios/pcsx2/{bios,cheats,cheats_ni,cheats_ws,logs,memcards,shaders,textures}"
          "/bios/fbneo/{cheats,ips,patched,romdata,blend}"
          "/bios/dc/textures"
          "/bios/HdPacks"
          "/bios/Mupen64plus/{cache,hires_texture}"
          "/storage/rpcs3/dev_hdd0/home/00000001/savedata"
          "/storage/psvita/Vita3K/ux0/user/00/savedata"
        ];
      };

      folders.recomps = {
        path = "/mnt/games/Recomps";
        devices = [ "steamdeck" ];
        versioning = {
          type = "simple";
          params = { keep = "10"; cleanoutDays = "30"; };
        };
      };
    };
  };
}
