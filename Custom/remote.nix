{ config, lib, pkgs, ... }:

{
  # RDP
  #services.gnome.gnome-remote-desktop.enable = true;
  #systemd.services.gnome-remote-desktop = { wantedBy = [ "graphical.target" ]; };

  # networking.firewall.allowedTCPPorts = [ 3389 ];

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  # services.gnome.gnome-remote-desktop.enable = true;
  # networking.networkmanager.wifi.powersave = false;

  services.usbmuxd.enable = true;

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      pipewire
    ];
  };

  environment.systemPackages = with pkgs; [
    libimobiledevice
  ];

}
