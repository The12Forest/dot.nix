{ config, pkgs, ... }:

{
    home.sessionPath = [
        "$HOME/.opencode/bin"
    ];

    programs.bash = {
        enable = true;
        enableCompletion = true;

        historySize = 200;
        historyFileSize = 200000;
        historyControl = [ "ignoreboth" ];


        shellOptions = [
            "histappend"
        ];
    };
}
