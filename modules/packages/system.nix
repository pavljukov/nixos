{ pkgs, ... }:

{
  # Базовый системный инструментарий (доступен всем пользователям).
  environment.systemPackages = with pkgs; [
    # Редакторы и базовые утилиты.
    micro
    vim
    git
    wget
    curl
    tree
    jq
    rsync

    # Диагностика оборудования и системы.
    pciutils      # lspci
    usbutils      # lsusb
    lm_sensors    # температуры
    htop
    btop
    powertop      # анализ энергопотребления
    nvme-cli
    smartmontools

    # Nix-инструменты.
    nix-tree
    nixfmt        # форматирование Nix (RFC-style)
    nh            # удобная обёртка над nixos-rebuild
  ];

  # Удобный просмотрщик системного журнала и прочее уже в systemd.
}
