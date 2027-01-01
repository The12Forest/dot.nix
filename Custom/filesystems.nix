{ config, pkgs, ... }:

{
 fileSystems."/home/manuel/Projects" =
   { device = "/dev/disk/by-uuid/1C5ADE2E064E1B96";
     fsType = "ntfs";
     options = ["uid=1000" "gid=1000"];
   };
}