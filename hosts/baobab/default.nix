# TODO: look into root encryption using TPM. Not that I really need it for
# baobab but it would be cool. Clevis seems to be the tool for that?
# https://github.com/latchset/clevis
# https://wiki.archlinux.org/title/Clevis
# https://nixos.org/manual/nixos/stable/#module-boot-clevis
{pkgs, ...}: {
  imports = [
    ./backup-target.nix
    ./boot-assesment.nix
    ./hardware.nix
    ./netdata.nix
    ./power.nix
    ./ssh.nix
  ];

  networking.hostName = "baobab";
  networking.hostId = "89bc3a8c"; # chosen by a fair dice roll, guaranteed to be random

  nix.settings.experimental-features = ["flakes" "nix-command"];

  networking.firewall.enable = false;
  services.fail2ban.enable = true;

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Set your time zone.
  time.timeZone = "Europe/Prague";

  users.users.hana = {
    isNormalUser = true;
    description = "hana";
    extraGroups = ["wheel"];
    shell = pkgs.zsh;
  };

  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "25.05";
}
