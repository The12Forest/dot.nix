{ config, lib, pkgs, ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    nvidiaSettings = true;
    powerManagement.enable = true;
    powerManagement.finegrained = false;
    powerManagement.kernelSuspendNotifier = false;
    package = config.boot.kernelPackages.nvidiaPackages.stable; #latest
    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;
      amdgpuBusId = "PCI:6:0:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # Fixes nvidia-drm/Wayland freezes:
  # "mapping multiple BARs" / "Failed to map NvKmsKapiMemory" -> disable Resizable BAR
  # "Failed to apply atomic modeset" -> preserve video memory + fbdev fallback
  boot.extraModprobeConfig = ''
    options nvidia NVreg_EnableResizableBar=0
    options nvidia NVreg_PreserveVideoMemoryAllocations=1
    options nvidia_drm fbdev=1
  '';

  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  specialisation.nvidia-sync.configuration = {
    system.nixos.tags = [ "nvidia-sync" ];
    hardware.nvidia.prime = {
      offload.enable = lib.mkForce false;
      offload.enableOffloadCmd = lib.mkForce false;
      sync.enable = true;
    };
    services.udev.extraRules = ''
      SUBSYSTEM=="drm", KERNEL=="card*", KERNELS=="0000:01:00.0", TAG+="mutter-device-preferred-primary"
    '';
  };

  nixpkgs.overlays = [
    (final: prev:
      prev.lib.optionalAttrs (prev.stdenv.hostPlatform.system == "x86_64-linux") {
        pkgsi686Linux = prev.pkgsi686Linux.extend (i686Final: i686Prev: {
          moreutils = final.moreutils;
        });
      }
    )
  ];
}