{ pkgs, ... }:

{
  # Пользовательские приложения и инструменты. Системные утилиты — в
  # modules/packages/*. Здесь — то, что относится к рабочему окружению.
  home.packages = with pkgs; [
    # Файловый менеджер (требование проекта: Nemo).
    nemo-with-extensions

    # Браузер.
    firefox

    # Мессенджеры.
    slack              # Slack Desktop
    telegram-desktop   # Telegram Desktop

    # Редактор кода.
    vscode             # Visual Studio Code

    # Wayland-инструменты (скриншоты, буфер обмена, яркость, медиа).
    grim
    slurp
    wl-clipboard
    brightnessctl
    playerctl
    libnotify

    # Повседневные утилиты.
    eza
    bat
    fd
    ripgrep
    fzf
    btop
    fastfetch
    unzip
    p7zip

    # Просмотр изображений и документов.
    imv
    evince
  ];

  # XDG user dirs (Documents, Pictures и т.п.) для корректной работы приложений.
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };
}
