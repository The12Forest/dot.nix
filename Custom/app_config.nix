{ config, lib, pkgs, ... }:


{
  #Beszel
  imports = [ ./app_config_beszel.nix ];
  
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
    host = "0.0.0.0";
    loadModels = [ 
      # "qwen3.5:9b" 
      "qwen3.5:4b" 
      # "granite4.1:8b" 
      # "qwen3-vl:8b" 
      # "qwen2.5-coder:14b" 
      # "llama3.1:8b" 
      "llama3.2:3b" 
      "llama3.2:1b" 
      "llama2:7b" 
      "llama2-uncensored:7b" 
      "llama3-gradient:8b" 
      "deepseek-r1:14b" 
      "deepseek-r1:7b" 
      "deepseek-r1:8b" 
      "deepseek-r1:1.5b" 
    ];
  };

  # Modrinth
  environment.sessionVariables = {
    WEBKIT_DISABLE_DMABUF_RENDERER = "1";
  };

  # Sudo
  security.sudo.extraRules = [
    {
      users = [ "manuel" ];
      commands = [
        {
          command = "/run/current-system/sw/bin/nixos-rebuild";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/reboot";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/poweroff";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/systemctl reboot";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/systemctl poweroff";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  services.xserver.xkb = {
    layout = "us,ch(de)";
    options = "grp:win_space_toggle";
  };

  #Playwright
  environment.variables = {
    PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers}";
    PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";
  };

  #Btop
  environment.systemPackages = [
    (pkgs.btop.override { cudaSupport = true; })
  ];
}