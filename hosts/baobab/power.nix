{...}: {
  systemd.sleep.settings.Sleep = {
    AllowSuspend = false;
    AllowHibernation = false;
    AllowHybridSleep = false;
    AllowSuspendThenHibernate = false;
  };

  services.tlp = {
    enable = true;
    settings = {
      # I don't need much CPU performance from the machine, the
      # main priority is power efficiency when idle (currently
      # around 13.5 W) and quiet operation even under some load.
      TLP_DEFAULT_MODE = "BAT";
      TLP_PERSISTENT_DEFAULT = 1;

      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 20;

      START_CHARGE_THRESH_BAT0 = 60;
      STOP_CHARGE_THRESH_BAT0 = 80;
    };
  };

  services.upower = {
    enable = true;

    # UPower requires low > critical > action, or it silently falls back to its
    # built-in 20/5/2 defaults. services.upower doesn't check that but maybe it
    # should? TODO think if that could be a nixpkgs contribution ^^
    percentageLow = 50;
    percentageCritical = 45;
    percentageAction = 40;
    criticalPowerAction = "PowerOff";
  };

  # The upstream upower.service is WantedBy=graphical.target but that's useless
  # on a headless laptop-server :/ That's something that could also be handled
  # at `services.upower` level because we know if the machine we're configuring
  # is headless or not. TODO maybe another nixpkgs contribution?
  systemd.services.upower.wantedBy = ["multi-user.target"];

  # This is needed because otherwise systemd-logind spams the journal with:
  # Requested suspend operation not supported, ignoring.
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };
}
