{ pkgs, ... }:
{
  services.samba = {
    enable = true;
    package = pkgs.samba4Full;
    openFirewall = true;
    usershares.enable = true;

    settings = {
      global = {
        "workgroup" = "WORKGROUP";
        "server string" = "nephtis";
        "map to guest" = "Bad User";
      };

      hdd = {
        path = "/mnt/hdd";
        browseable = "yes";
        "read only" = "yes";
        "guest ok" = "yes";
      };
    };
  };

  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };

  users.users.gab.extraGroups = [ "samba" ];
}
