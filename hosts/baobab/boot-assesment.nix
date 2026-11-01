{
  config,
  pkgs,
  ...
}: {
  # https://systemd.io/AUTOMATIC_BOOT_ASSESSMENT/
  boot.loader.systemd-boot.bootCounting = {
    enable = true;
    tries = 2;
  };

  # Boot assesment timer. Will restart the system unless a succesful health
  # check (declared below) cancels it. systemd-boot can then boot an older
  # nixos generation via the boot counting mechanism.
  systemd.timers.boot-deadline = {
    # sysinit.target might sound more reasonable but I once lost access to
    # baobab for a few weeks because a ZFS configuration error that got the
    # boot stuck before local-fs.target, and I want to avoid repeating that ><
    # That's the reason for the target choice. See `man 7 bootup` for more
    # details, there's a really pretty ascii diagram explaining the different
    # targets systemd goes through during the boot process :3
    wantedBy = ["local-fs-pre.target"];
    before = ["local-fs-pre.target" "shutdown.target"];
    conflicts = ["shutdown.target"];

    unitConfig = {
      # Only start the timer if boot counting is enabled for the current boot entry.
      # https://www.freedesktop.org/software/systemd/man/latest/systemd-boot.html#LoaderBootCountPath
      ConditionPathExists = "/sys/firmware/efi/efivars/LoaderBootCountPath-4a67b082-0a4c-41cf-b6c7-440b29bb8c4f";
      DefaultDependencies = false;
    };

    timerConfig = {
      OnBootSec = "10min";
      Unit = "boot-deadline-reboot.service";
    };
  };

  # Reboots the system if the timer expires.
  systemd.services.boot-deadline-reboot = {
    unitConfig.DefaultDependencies = false;
    conflicts = ["shutdown.target"];
    before = ["shutdown.target"];

    serviceConfig = {
      Type = "oneshot";
      AccuracySec = "1s";
      ExecStart = "${config.systemd.package}/bin/systemctl --no-block reboot";
    };
  };

  # TODO nějaký žblept tady
  systemd.services.boot-health-check = {
    description = "Verify we can still be reached before blessing this boot";
    requiredBy = ["boot-complete.target"];
    before = ["boot-complete.target"];
    after = ["sshd.service" "network-online.target"];
    wants = ["sshd.service" "network-online.target"];
    path = with pkgs; [config.systemd.package iproute2 gnugrep coreutils];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      # Check if sshd is up. Keep checking until it is or the timer expires.
      until systemctl is-active --quiet sshd.service; do
          sleep 5
      done

      # sshd is up; stop the timer and let systemd-bless-boot bless this entry
      systemctl stop boot-deadline.timer || true
    '';
  };
}
