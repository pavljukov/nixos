{ pkgs, ... }:

{
  # XDG Desktop Portals: демонстрация экрана, выбор файлов, скриншоты.
  # Портал Hyprland добавляется модулем programs.hyprland; здесь дополняем
  # GTK-порталом для диалогов выбора файлов в приложениях без нативного.
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    # Hyprland-портал ставит programs.hyprland; задаём его как основной бэкенд.
    config.common.default = [ "hyprland" "gtk" ];
  };

  # Подсказываем Electron/Chromium-приложениям использовать Wayland напрямую.
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
