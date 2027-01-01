{ config, lib, pkgs, ... }:

let
  mySecrets = import ./Credentials/Beszel.nix;
in
{
  services.beszel.agent = {
    enable = true;
    openFirewall = false;

    package = pkgs.beszel.overrideAttrs (old: {
      env = (old.env or {}) // { CGO_ENABLED = 1; };
      tags = (old.tags or []) ++ [ "glibc" ];
    });

    extraPath = [ config.boot.kernelPackages.nvidia_x11.bin ];

    environment = {
      LISTEN = "45876";
      HUB_URL = mySecrets.beszelHubUrl;
      KEY = mySecrets.beszelKey;
      TOKEN = mySecrets.beszelToken;
      GPU_COLLECTOR = "nvml,amd_sysfs";
    };
  };

  systemd.services.beszel-agent.serviceConfig = {
    PrivateDevices = lib.mkForce false;
  };

  systemd.services.beszel-agent.environment.LD_LIBRARY_PATH =
    "/run/opengl-driver/lib:/run/opengl-driver-32/lib";
}

