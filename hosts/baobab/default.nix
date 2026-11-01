# todo
# udev rule for shutdown on battery low
#   https://superuser.com/a/1850835
{pkgs, ...}: {
  imports = [
    ./backup-target.nix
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
