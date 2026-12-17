{ pkgs, ... }:

let
  # Запуск графической сессии Hyprland под управлением UWSM (systemd user units).
  hyprlandSession = "${pkgs.uwsm}/bin/uwsm start -- hyprland.desktop";
in
{
  # greetd без SDDM/GDM/LightDM.
  services.greetd = {
    enable = true;
    settings = {
      # initial_session выполняется ОДИН РАЗ после загрузки: автоматический вход
      # основного пользователя прямо в Hyprland. Немедленная блокировка сессии
      # обеспечивается пользовательской службой dms-lock-on-start (home/dms.nix).
      initial_session = {
        command = hyprlandSession;
        user = "ipavlyukov";
      };

      # default_session используется после ручного выхода или для восстановления:
      # минимальный greeter tuigreet, требующий аутентификации. Автологин здесь
      # НЕ выполняется, поэтому цикла автоматического входа не возникает.
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --asterisks --cmd '${hyprlandSession}'";
        user = "greeter";
      };
    };
  };

  # greetd работает на отдельном VT; TTY остаются доступны для восстановления.
  # Доступ в TTY1..6 обеспечивает getty по умолчанию (не трогаем).

  # Гарантированная блокировка перед уходом в сон обеспечивается:
  #  - встроенной реакцией DMS на сигнал logind PrepareForSleep (lock-before-sleep);
  #  - пользовательской службой dms-lock-on-start при каждом старте сессии.
  # Системная подстраховка: не размораживать сессию без блокировки — logind
  # по умолчанию посылает сигнал блокировки сессии при suspend.
  services.logind.settings.Login.IdleAction = "ignore";
}
