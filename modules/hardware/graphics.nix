{ pkgs, lib, ... }:

{
  # Intel UHD Graphics 620 (Whiskey Lake). Аппаратное ускорение и VA-API.
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      # Современный VA-API драйвер Intel (Gen8+). Задаём iHD как основной.
      intel-media-driver
      # Устаревший драйвер как запасной для отдельных приложений.
      intel-vaapi-driver
      # Vulkan-слой и видео-движок.
      vpl-gpu-rt
      libvdpau-va-gl
    ];
  };

  # Явно указываем современный VA-API драйвер iHD для аппаратного
  # декодирования видео (подтверждено: GPU 8086:3ea0).
  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

  # Пакеты для диагностики аппаратного декодирования.
  environment.systemPackages = with pkgs; [
    libva-utils
    intel-gpu-tools
  ];

  # Ранняя загрузка модуля i915 для корректной работы KMS и яркости.
  boot.initrd.kernelModules = lib.mkDefault [ "i915" ];
}
