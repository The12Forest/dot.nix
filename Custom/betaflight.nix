{ config, pkgs, lib, ... }:

let
  nixgl = import (pkgs.fetchFromGitHub {
    owner = "nix-community";
    repo = "nixGL";
    rev = "main";
    sha256 = "fbRQzIGPkjZa83MowjbD2ALaJf9y6KMDdJBQMKFeY/8=";
  }) { inherit pkgs; };

  betaflight-configurator-unwrapped = pkgs.appimageTools.wrapType2 {
    pname = "betaflight-configurator";
    version = "2026.6.2";

    src = pkgs.fetchurl {
      url = "https://github.com/betaflight/betaflight-configurator/releases/download/2026.6.2/Betaflight-2026.6.2-amd64.AppImage";
      sha256 = "14fqkkks4p0adir8lw8wssf70v52kzl5sgv6ggrkfd6ja8v9vh4l";
    };

    extraPkgs = pkgs: with pkgs; [
      webkitgtk_4_1
      libayatana-appindicator
      openssl
      glib-networking
      mesa
      libGL
    ];
  };

  betaflight-configurator = pkgs.writeShellScriptBin "betaflight-configurator" ''
    exec ${nixgl.nixGLIntel}/bin/nixGLIntel ${betaflight-configurator-unwrapped}/bin/betaflight-configurator "$@"
  '';

  betaflight-desktop-item = pkgs.makeDesktopItem {
    name = "betaflight-configurator";
    desktopName = "Betaflight Configurator";
    comment = "Configuration tool for Betaflight flight controllers";
    exec = "betaflight-configurator";
    icon = "betaflight-configurator";
    categories = [ "Utility" ];
    terminal = false;
  };
in
{
  environment.systemPackages = [
    betaflight-configurator
    betaflight-desktop-item
  ];

  users.users.manuel.extraGroups = [ "dialout" ];
  services.udev.extraRules = ''
    SUBSYSTEM=="tty", GROUP="dialout", MODE="0660"
  '';
}