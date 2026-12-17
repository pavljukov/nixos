{ pkgs, ... }:

{
  home = {
    # Home Manager управляет окружением существующего пользователя.
    username = "ipavlyukov";
    homeDirectory = "/home/ipavlyukov";

    # Явно устанавливаем CLI, чтобы конфигурацию можно было инспектировать
    # командой home-manager из пользовательской сессии.
    packages = [ pkgs.home-manager ];

    # Версия совместимости пользовательских данных; не является версией пакетов.
    stateVersion = "26.11";
  };

  # Включает служебные файлы интеграции Home Manager в пользовательском профиле.
  programs.home-manager.enable = true;
}
