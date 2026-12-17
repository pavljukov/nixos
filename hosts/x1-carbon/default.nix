{ ... }:

{
  imports = [
    # Разметка дисков и модули ядра, сгенерированные установщиком. Не правим вручную.
    ./hardware-configuration.nix

    # Ядро системы.
    ../../modules/core/boot.nix
    ../../modules/core/nix.nix
    ../../modules/core/locale.nix
    ../../modules/core/users.nix
    ../../modules/core/security.nix

    # Оборудование ноутбука.
    ../../modules/hardware/graphics.nix
    ../../modules/hardware/power.nix
    ../../modules/hardware/firmware.nix
    ../../modules/hardware/bluetooth.nix

    # Графическое окружение.
    ../../modules/desktop/audio.nix
    ../../modules/desktop/fonts.nix
    ../../modules/desktop/portals.nix
    ../../modules/desktop/hyprland.nix
    ../../modules/desktop/greetd.nix
    ../../modules/desktop/dms.nix

    # Сервисы.
    ../../modules/services/networking.nix
    ../../modules/services/flatpak.nix
    ../../modules/services/printing.nix
    ../../modules/services/maintenance.nix

    # Виртуализация.
    ../../modules/virtualisation/libvirt.nix

    # Системные пакеты.
    ../../modules/packages/system.nix
    ../../modules/packages/development.nix
  ];

  # Имя машины сохранено из установленной системы, чтобы ничего не сломать.
  networking.hostName = "nixos";

  # Версия совместимости данных установки. НЕ меняется при обновлении NixOS.
  system.stateVersion = "26.11";
}
