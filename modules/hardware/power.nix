{ pkgs, ... }:

{
  # Power Profiles Daemon — три профиля (power-saver / balanced / performance).
  # НЕ ставим одновременно с TLP или auto-cpufreq (требование проекта).
  services.power-profiles-daemon.enable = true;

  # UPower публикует состояние батареи через D-Bus (нужен DMS и индикаторам).
  services.upower = {
    enable = true;
    # Безопасные пороги: критический разряд -> гибернация/выключение.
    percentageLow = 15;
    percentageCritical = 7;
    percentageAction = 3;
    criticalPowerAction = "Hibernate";
  };

  # Профиль Balanced по умолчанию выставляется при старте.
  systemd.services.set-default-power-profile = {
    description = "Установить профиль питания Balanced по умолчанию";
    wantedBy = [ "multi-user.target" ];
    after = [ "power-profiles-daemon.service" ];
    requires = [ "power-profiles-daemon.service" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl set balanced";
    };
  };

  # Ограничение максимального заряда аккумулятора 80% для продления срока службы.
  # X1 Carbon Gen 7 поддерживает charge_control_end_threshold (подтверждено).
  # Реализовано напрямую через sysfs без конфликтующих служб.
  systemd.services.battery-charge-threshold = {
    description = "Ограничить заряд аккумулятора 80%";
    wantedBy = [ "multi-user.target" ];
    after = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.bash}/bin/bash -c 'echo 80 > /sys/class/power_supply/BAT0/charge_control_end_threshold'";
    };
  };

  # Корректное поведение при закрытии крышки и кнопке питания.
  # Закрытие крышки -> suspend (блокировка обеспечивается отдельно lock-сервисом
  # и hook before-sleep в desktop/greetd.nix). Используется freeform settings,
  # актуальный для NixOS 26.11.
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
    HandlePowerKey = "suspend";
  };

  # Яркостью управляет brightnessctl (через udev/logind) и DMS; отдельные
  # сервисы управления яркостью не нужны.
}
