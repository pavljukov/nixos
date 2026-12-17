{ ... }:

{
  # Bluetooth (Intel 9560 — совмещённый Wi-Fi/BT контроллер).
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General = {
      # Поддержка современных аудио-кодеков и быстрый реконнект устройств.
      Experimental = true;
      FastConnectable = true;
    };
  };

  # Управление Bluetooth выполняется через DMS; отдельный GUI blueman не ставим,
  # чтобы не дублировать функциональность DMS (требование проекта).
}
