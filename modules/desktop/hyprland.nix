{ ... }:

{
  # Hyprland как основной Wayland-композитор. UWSM запускает сессию как набор
  # user units systemd (корректное окружение, XDG autostart, аккуратное
  # завершение). Пользовательская конфигурация — в home/hyprland.nix.
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  # Единственное графическое окружение — Hyprland. KDE/GNOME/SDDM/GDM не ставим.

  # Переменные окружения сессии, полезные на уровне системы.
  environment.sessionVariables = {
    # Указываем тип сессии для корректной работы приложений и порталов.
    XDG_SESSION_TYPE = "wayland";
    # Курсор по умолчанию (переопределяется темой в home/theme.nix).
    XCURSOR_SIZE = "24";
  };
}
