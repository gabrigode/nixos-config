{
  fileSystems."/mnt/hdd" = {
    device = "/dev/disk/by-uuid/f7740c0e-9bbb-4e36-aff7-a68dd5d46a64";
    fsType = "ext4";
    options = [ "defaults" "noatime" "nofail" "x-gvfs-show" "x-gvfs-name=hdd"];
  };

  fileSystems."/mnt/games" = {
    device = "/dev/disk/by-uuid/3f93b94f-f299-45df-8d4d-5f319d107ec3";
    fsType = "btrfs";
    options = [ "defaults" "noatime" "compress=zstd" "nofail" "x-gvfs-show" "x-gvfs-name=games" ];
  };
}
