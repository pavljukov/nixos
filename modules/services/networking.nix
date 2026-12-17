{ ... }:

{
  # NetworkManager управляет Wi-Fi (Intel 9560) и проводными подключениями.
  networking.networkmanager = {
    enable = true;
    wifi.powersave = true; # экономия энергии Wi-Fi при простое
  };

  # Управление сетью выполняется из DMS; апплеты не дублируем.

  # NetworkManager-wait-online оставлен включённым (по умолчанию): он делает
  # network-online.target осмысленным, чтобы зависящие от сети службы (например
  # flatpak-add-flathub) запускались после реальной готовности сети и DNS.
}
