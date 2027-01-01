{ config, pkgs, ... }:

{
    programs.git = {
        enable = true;
        settings.user = {
            name = "The12Forest";
            email = "manuel@steka.ch";
        };
    };
}
