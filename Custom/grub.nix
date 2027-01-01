{ config, pkgs, lib, ... }:

let
  # Reordering fuer die NixOS-Eintraege im Root-Menue:
  #   1. "NixOS - Default"            (aktuelle Generation, bleibt oben)
  #   2. "NixOS - Default - NVIDIA GPU" (nvidia-sync Specialisation, direkt darunter)
  #   3. alle uebrigen Root-Eintraege "NixOS..." -> Submenu "Other NixOS Generations"
  # Die aelteren Generationen liegen ohnehin im NixOS-eigenen Submenu
  # "NixOS - All configurations".
  reorderGrubMenu = pkgs.writeShellScript "reorder-grub-menu" ''
    set -euo pipefail
    export PATH=${lib.makeBinPath [ pkgs.coreutils ]}:$PATH

    GRUB_CFG="''${1:-/boot/grub/grub.cfg}"

    if [ ! -f "$GRUB_CFG" ]; then
      echo "reorder-grub-menu: $GRUB_CFG not found, skipping" >&2
      exit 0
    fi

    TMP="$(mktemp)"
    trap 'rm -f "$TMP"' EXIT

    ${pkgs.gawk}/bin/awk -v spec="nvidia-sync" -v suffix=" - NVIDIA GPU" '
    {
        o = $0
        n_open  = gsub(/{/, "{", o)
        o = $0
        n_close = gsub(/}/, "}", o)
        depth += n_open - n_close

        buf = buf $0 "\n"

        if (depth == 0) {
            nblocks++
            blocks[nblocks] = buf
            buf = ""
        }
    }
    END {
        nnix = 0
        marker_idx = 0
        for (i = 1; i <= nblocks; i++) {
            if (blocks[i] ~ /^[ \t]*menuentry[ \t]+"NixOS/) {
                nnix++
                nixidx[nnix] = i
            }
            if (blocks[i] ~ /@OTHER_NIXOS_GENERATIONS@/) {
                marker_idx = i
            }
        }

        if (nnix <= 1) {
            for (i = 1; i <= nblocks; i++) {
                if (i == marker_idx) continue   # marker never rendered on its own
                printf "%s", blocks[i]
            }
            exit
        }

        # Titel des ersten NixOS-Eintrags ermitteln (z.B. "NixOS - Default")
        first = nixidx[1]
        match(blocks[first], /menuentry "[^"]*"/)
        title = substr(blocks[first], RSTART + 11, RLENGTH - 12)

        # Alle weiteren Root-Eintraege aufteilen: Specialisation oder "other"
        nspec = 0
        nother = 0
        for (j = 2; j <= nnix; j++) {
            idx = nixidx[j]
            skip[idx] = 1
            if (index(blocks[idx], spec) > 0) {
                nspec++
                specidx[nspec] = idx
            } else {
                nother++
                otheridx[nother] = idx
            }
        }

        submenu = ""
        if (nother > 0) {
            submenu = "submenu \"Other NixOS Generations\" {\n"
            for (j = 1; j <= nother; j++) {
                submenu = submenu blocks[otheridx[j]]
            }
            submenu = submenu "}\n"
        }

        for (i = 1; i <= nblocks; i++) {
            if (skip[i] == 1) continue
            if (i == marker_idx) {
                # marker line found -> place the submenu exactly here
                printf "%s", submenu
                continue
            }
            printf "%s", blocks[i]

            # direkt unter dem ersten NixOS-Eintrag: die NVIDIA-Variante(n)
            if (i == first) {
                for (j = 1; j <= nspec; j++) {
                    b = blocks[specidx[j]]
                    sub(/menuentry "[^"]*"/, "menuentry \"" title suffix "\"", b)
                    printf "%s", b
                }
            }
        }

        # fallback: no marker was placed in extraEntries -> append at the end
        if (marker_idx == 0 && submenu != "") {
            printf "%s", submenu
        }
    }
    ' "$GRUB_CFG" > "$TMP"

    chmod 644 "$TMP"
    mv "$TMP" "$GRUB_CFG"
  '';
in
{
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    # UEFI: echten NVRAM-Eintrag "NixOS-boot" anlegen (kein Removable-Fallback),
    # damit die Firmware das GRUB auf der ESP /dev/nvme1n1p6 findet.
    efiInstallAsRemovable = false;
    device = "nodev";         # UEFI, kein MBR-Device noetig
    useOSProber = false;      # /boot ist eine isolierte Partition, os-prober
                               # wuerde hier eh nichts finden - schadet aber
                               # trotzdem nicht, es abzuschalten
    configurationLimit = 100;  # wie viele Generationen ueberhaupt einen Eintrag bekommen
    default = 0;               # immer der erste Root-Eintrag (aktuelle NixOS-Generation)

    # splashImage nicht gesetzt -> NixOS verwendet automatisch sein
    # Standardbild (das offizielle Nix-Logo, dunkelgrauer Hintergrund):
    #   pkgs.nixos-artwork.wallpapers.simple-dark-gray-bootloader
    # Um die Originaldatei zu bekommen und selbst einzufaerben:
    #   nix build nixpkgs#nixos-artwork.wallpapers.simple-dark-gray-bootloader
    #   -> ./result/share/backgrounds/nixos/nix-wallpaper-simple-dark-gray_bootloader.png
    # Danach hier z.B.:
    #   splashImage = /etc/nixos/assets/my-bg.png;

    # Die Zeile "# @OTHER_NIXOS_GENERATIONS@" in extraEntries ist ein Marker:
    # reorder-grub-menu ersetzt genau diese Zeile durch das
    # "Other NixOS Generations"-Submenu (nur wenn es solche Eintraege gibt).
    # Fehlt der Marker, wird das Submenu am Ende angehaengt (Fallback).
    extraEntries = ''
      # menuentry "macOS (OpenCore)" {
      #   insmod part_gpt
      #   insmod fat
      #   search --no-floppy --fs-uuid --set=root 786C-D7FF
      #   chainloader /EFI/OC/OpenCore.efi
      # }

      menuentry "Windows" {
        insmod part_gpt
        insmod fat
        search --no-floppy --fs-uuid --set=root 786C-D7FF
        chainloader /EFI/Microsoft/Boot/bootmgfw.efi
      }

      # @OTHER_NIXOS_GENERATIONS@

      submenu "Additional Boot Options" {
        # Weitere Eintraege hier ergaenzen, z.B. Memtest, UEFI-Firmware-Setup,
        # weitere OS-Installationen etc. Aktuell leer.
        if [ "$grub_platform" = "efi" ]; then
          fwsetup --is-supported
          if [ "$?" = 0 ]; then
            menuentry "UEFI Firmware Settings" {
              fwsetup
            }
          fi
        fi
      }
    '';

    extraInstallCommands = ''
      ${reorderGrubMenu} /boot/grub/grub.cfg
    '';
  };

  # Geteilte Bootloader-Option (nicht grub-spezifisch): 600s bevor
  # automatisch der Default-Eintrag (= aktuelle NixOS-Generation) gebootet wird.
  boot.loader.timeout = 600;
}