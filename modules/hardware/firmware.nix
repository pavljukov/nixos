{ ... }:

{
  # Распространяемые прошивки (Wi-Fi 9560, Bluetooth, GPU и т.п.).
  hardware.enableRedistributableFirmware = true;

  # Обновление прошивок устройств (UEFI capsule, Thunderbolt и др.).
  services.fwupd.enable = true;

  # Микрокод процессора Intel подгружается через nixos-hardware/CPU-модуль,
  # но включаем явно на случай отключения профиля.
  hardware.cpu.intel.updateMicrocode = true;
}
