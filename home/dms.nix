{ config, pkgs, ... }:

let
  dmsBin = "${config.programs.dank-material-shell.package}/bin/dms";

  # Скрипт немедленной блокировки при старте сессии с подтверждением состояния
  # и безопасным завершением сессии при неудаче (требования безопасности проекта).
  lockOnStart = pkgs.writeShellApplication {
    name = "dms-lock-on-start";
    runtimeInputs = [ pkgs.coreutils pkgs.systemd pkgs.uwsm ];
    text = ''
      set -u
      DMS=${dmsBin}

      # Безопасный выход: не оставляем незаблокированный рабочий стол доступным.
      bail() {
        echo "dms-lock-on-start: $1 — завершаем сессию, возврат к greeter" >&2
        uwsm stop || loginctl terminate-session "''${XDG_SESSION_ID:-}" || true
        exit 1
      }

      # 1) Дождаться готовности IPC DMS (условие готовности, а не фиксированный
      #    sleep: опрашиваем, пока lock isLocked не вернёт корректное true/false).
      ready=0
      for _ in $(seq 1 150); do
        if state="$("$DMS" ipc call lock isLocked 2>/dev/null)"; then
          if [ "$state" = "true" ] || [ "$state" = "false" ]; then ready=1; break; fi
        fi
        sleep 0.2
      done
      [ "$ready" -eq 1 ] || bail "IPC DMS не ответил за отведённое время"

      # 2) Запросить блокировку.
      "$DMS" ipc call lock lock || true

      # 3) Подтвердить, что блокировка действительно активна (sessionLock.secure).
      locked=0
      for _ in $(seq 1 75); do
        if [ "$("$DMS" ipc call lock isLocked 2>/dev/null)" = "true" ]; then locked=1; break; fi
        sleep 0.2
      done
      [ "$locked" -eq 1 ] || bail "блокировка не подтверждена"

      echo "dms-lock-on-start: экран заблокирован (sessionLock.secure=true)"
    '';
  };
in
{
  # DMS (Dux Modular Shell) — панель, трей, уведомления, launcher, управление
  # звуком/Bluetooth/Wi-Fi/яркостью/питанием, календарь, буфер обмена, экран
  # блокировки и idle. Заменяет waybar/swaync/rofi/hyprlock/hypridle/swayidle.
  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true; # dms.service в составе графической сессии

    # Полный профиль настроек и внешнего вида DMS, перенесён с основной машины
    # (панель/виджеты, тема Catppuccin Macchiato+Flamingo, экран блокировки,
    # поведение, плотность, блюр и т.д.) — читается из ./dms/settings.json.
    # Поверх накладываем idle/блокировку/suspend хоста и host-специфичные правки.
    settings =
      (builtins.fromJSON (builtins.readFile ./dms/settings.json))
      // {
        # Idle/блокировка/suspend (безопасность). Значения в секундах:
        # 5 мин -> блокировка; +5 мин -> выключение дисплея (итого 10);
        # от аккумулятора 20 мин -> suspend; интеграция с loginctl.
        acLockTimeout = 300;
        acPostLockMonitorTimeout = 300;
        acMonitorTimeout = 0;
        acSuspendTimeout = 0; # от сети не усыпляем автоматически
        batteryLockTimeout = 300;
        batteryPostLockMonitorTimeout = 300;
        batteryMonitorTimeout = 0;
        batterySuspendTimeout = 1200; # 20 мин от аккумулятора
        lockBeforeSuspend = true;
        loginctlLockIntegration = true;

        # Единственный источник блокировки при старте — служба dms-lock-on-start
        # (с подтверждением и безопасным завершением). Встроенный lockAtStartup
        # DMS отключаем: две одновременные блокировки гасят друг друга (toggle),
        # и сессия оставалась разблокированной.
        lockAtStartup = false;

        # Host-специфичные правки: ноутбучная клавиатура (без mac-варианта,
        # раскладки us,ru + Caps Lock) и аппаратный лимит заряда 80%.
        keyboardVariants = "";
        keyboardLayoutNameLabelOverrides = {
          us = "US";
          ru = "RU";
        };
        batteryChargeLimit = 80;

        # Шрифт на хосте установлен как вариативный «Google Sans Flex» (без
        # отдельного начертания Medium) — используем имя семейства, чтобы DMS
        # не искал несуществующее «Google Sans Flex Medium».
        fontFamily = "Google Sans Flex";
      };
  };

  # Пользовательская тема Catppuccin для DMS (на неё ссылается customThemeFile
  # в settings.json). Темы DMS читает, но не изменяет — read-only symlink подходит.
  xdg.configFile = {
    "dms/themes/catppuccin/theme.json".source = ./dms/themes/catppuccin/theme.json;
    "dms/themes/catppuccin/preview-dark.svg".source = ./dms/themes/catppuccin/preview-dark.svg;
    "dms/themes/catppuccin/preview-light.svg".source = ./dms/themes/catppuccin/preview-light.svg;
  };

  # Немедленная блокировка при каждом старте графической сессии.
  systemd.user.services.dms-lock-on-start = {
    Unit = {
      Description = "Немедленная блокировка экрана при старте сессии (DMS)";
      After = [ "dms.service" "graphical-session.target" ];
      Requires = [ "dms.service" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${lockOnStart}/bin/dms-lock-on-start";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
