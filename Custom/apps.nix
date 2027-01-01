{ config, lib, pkgs, ... }:


let
  metrolistSrc = builtins.fetchTarball "https://github.com/MetrolistGroup/Metrolist/archive/refs/heads/main.tar.gz";
  metrolist = pkgs.callPackage "${metrolistSrc}/packaging/nix/package.nix" {
    release = builtins.fromJSON (builtins.readFile "${metrolistSrc}/packaging/release.json");
  };
in
{

  imports = [
    ./betaflight.nix
  ];
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    gnomeExtensions.appindicator
    gnomeExtensions.dash-to-dock
    steam
    firefox
    thunderbird
    gnome-terminal
    vscode
    vlc
    heroic
    curl
    git
    btop
    fastfetch
    tree
    remmina
    #moonlight-qt
    gnome-session  
    xorg-server
    # Minecraft und Java
    modrinth-app
    #temurin-bin-8
    #temurin-bin-17
    temurin-bin-25
    jq
    pciutils
    termius
    discord
    #whatsapp-electron
    #davinci-resolve
    onlyoffice-desktopeditors
    home-manager
    s-tui
    powerstat
    arduino-ide
    python3
    dnsutils
    #flameshot
    # p3x-onenote
    nodejs
    deno
    obsidian
    google-chrome
    chromium
    craftos-pc
    dotnet-sdk
    whatsie
    playwright-driver.browsers
    gcc
    restic
    persepolis
    anki
    wget
    ffmpeg
    go
    ollama
    gamescope # Rendering Steam Games in fixed Resolution
    rocmPackages.rocm-smi   # Nvidia-smi for amd GPU
    opencode
    powertop
    metrolist
    wireguard-tools
    speedtest-cli
    gnome-remote-desktop
  ];

  nixpkgs.config = {
    allowUnfree = true;
    permittedInsecurePackages = [
      "electron-39.8.10"
    ];
  };
}