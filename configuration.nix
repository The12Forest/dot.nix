{ config, lib, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./Custom/graphical.nix
      ./Custom/apps.nix
      ./Custom/app_config.nix
      ./Custom/users.nix
      ./Custom/remote.nix
      ./Custom/aliases.nix
      ./Custom/startup.nix
      ./Custom/grub.nix
      ./Custom/filesystems.nix

      # Home Manager
      (builtins.fetchTarball {
        url = "https://github.com/nix-community/home-manager/archive/release-26.05.tar.gz";
        sha256 = "1qsx6l8z2v2rzr47chfqvmr9585lcrb2wihixbklmz63nhsba6sb"; 
      } + "/nixos")
    ];

  # Use the systemd-boot EFI boot loader.
  boot.supportedFilesystems = ["ntfs"];
  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.resumeDevice = "/dev/disk/by-uuid/c96b69a9-c1d8-4146-b014-aa5ab3c105bc";

  networking.hostName = "ManuelPC";
  networking.nameservers = [ "10.10.2.9" "1.1.1.1" "8.8.8.8" ];
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Zurich";
  services.xserver.enable = true;
  programs.dconf.enable = true;
  networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  system.copySystemConfiguration = true;

  # Kommentar von Manuel nicht loeschen oder aendern!!!!!!
  system.stateVersion = "25.11";
}

