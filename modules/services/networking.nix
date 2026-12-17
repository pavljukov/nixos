{ ... }:

{
  # NetworkManager управляет Wi-Fi (Intel 9560) и проводными подключениями.
  networking.networkmanager = {
    enable = true;
    wifi.powersave = true; # экономия энергии Wi-Fi при простое
  };

  # Управление сетью выполняется из DMS; апплеты не дублируем.

  # Разрешаем ожидание сети только там, где это нужно (ускоряет загрузку).
  systemd.services.NetworkManager-wait-online.enable = false;
}
