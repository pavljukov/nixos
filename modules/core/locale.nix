{ pkgs, ... }:

{
  # Часовой пояс Москвы.
  time.timeZone = "Europe/Moscow";

  # Синхронизация времени (systemd-timesyncd, лёгкий NTP-клиент).
  services.timesyncd.enable = true;

  i18n = {
    # Английский интерфейс системы.
    defaultLocale = "en_US.UTF-8";

    # Российские региональные форматы: даты, числа, валюта, бумага и т.п.
    extraLocaleSettings = {
      LC_ADDRESS = "ru_RU.UTF-8";
      LC_IDENTIFICATION = "ru_RU.UTF-8";
      LC_MEASUREMENT = "ru_RU.UTF-8";
      LC_MONETARY = "ru_RU.UTF-8";
      LC_NAME = "ru_RU.UTF-8";
      LC_NUMERIC = "ru_RU.UTF-8";
      LC_PAPER = "ru_RU.UTF-8";
      LC_TELEPHONE = "ru_RU.UTF-8";
      LC_TIME = "ru_RU.UTF-8";
    };

    # Генерируем обе локали.
    supportedLocales = [
      "en_US.UTF-8/UTF-8"
      "ru_RU.UTF-8/UTF-8"
    ];
  };

  # Раскладки для графической сессии (XKB). Hyprland читает их же.
  # Переключение RU/EN по Caps Lock (требование проекта).
  services.xserver.xkb = {
    layout = "us,ru";
    options = "grp:caps_toggle";
  };

  # Консоль (TTY): кириллический шрифт и то же переключение по Caps Lock,
  # чтобы ввод в TTY-восстановлении был согласован с графической сессией.
  console = {
    useXkbConfig = true;
    font = "ter-v16n";
    packages = [ pkgs.terminus_font ];
  };
}
