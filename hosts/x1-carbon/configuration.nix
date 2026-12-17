{ pkgs, ... }:

{
  imports = [
    # Разметка дисков и модули initrd, созданные установщиком NixOS.
    ./hardware-configuration.nix
  ];

  # Загружаем систему через systemd-boot в UEFI и разрешаем обновлять EFI-записи.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking = {
    # Текущее имя машины сохранено, чтобы миграция на flake ничего не сломала.
    hostName = "nixos";

    # NetworkManager управляет Wi-Fi и проводными подключениями ноутбука.
    networkmanager.enable = true;
  };

  # Часовой пояс и русская локаль сохранены из установленной системы.
  time.timeZone = "Europe/Moscow";

  i18n = {
    defaultLocale = "ru_RU.UTF-8";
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
  };

  # UPower публикует состояние батареи и питания через D-Bus для throttled и DMS.
  services.upower.enable = true;

  # Базовая раскладка для XKB; раскладки Hyprland добавим отдельным этапом.
  services.xserver.xkb.layout = "ru";

  # Основной пользователь с доступом к сети и административной группе wheel.
  users.users.ipavlyukov = {
    isNormalUser = true;
    description = "Ivan Pavlyukov";
    extraGroups = [ "networkmanager" "wheel" ];
  };

  # Сохраняем существующий беспарольный sudo для удалённого администрирования.
  security.sudo.extraRules = [
    {
      users = [ "ipavlyukov" ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  # Включаем современный интерфейс Nix и поддержку flakes на уровне системы.
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Разрешаем несвободные пакеты, необходимые некоторым прошивкам и приложениям.
  nixpkgs.config.allowUnfree = true;

  # Минимальный системный набор для загрузки файлов, редактирования и Git.
  environment.systemPackages = with pkgs; [
    git
    micro
    wget
  ];

  # Оставляем SSH включённым как канал удалённого управления и восстановления.
  services.openssh.enable = true;

  # Версия совместимости данных установки. Её нельзя менять при обновлении NixOS.
  system.stateVersion = "26.11";
}
