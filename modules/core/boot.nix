{ lib, ... }:

{
  # Загрузчик сохранён из установленной системы: systemd-boot в UEFI.
  boot.loader.systemd-boot = {
    enable = true;
    # Ограничиваем число загрузочных записей, чтобы не захламлять ESP (/boot = 1 ГБ).
    configurationLimit = 10;
    # Небольшой таймаут меню, но достаточный для выбора старого поколения.
    editor = false; # Запрет правки параметров ядра в загрузчике (безопасность).
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = lib.mkDefault 3;

  # Чистый /tmp на каждую загрузку через tmpfs (ОЗУ 16 ГБ это позволяет).
  boot.tmp.useTmpfs = true;
  boot.tmp.tmpfsSize = "50%";

  # zram как сжатый своп в ОЗУ. При 16 ГБ 50% — разумный компромисс, снижает
  # обращения к физическому свопу на SSD и энергопотребление.
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };
  # Физический своп-раздел оставляем для hibernate-резерва, но приоритет отдаём zram.
  boot.kernel.sysctl = {
    "vm.swappiness" = 180;          # Активнее использовать zram (рекомендация для zram-zstd).
    "vm.watermark_boost_factor" = 0;
    "vm.watermark_scale_factor" = 125;
    "vm.page-cluster" = 0;
  };

  # Системный журнал с разумным ограничением размера, чтобы не разрастался.
  services.journald.settings.Journal = {
    SystemMaxUse = "500M";
    SystemMaxFileSize = "50M";
    MaxRetentionSec = "1month";
  };
}
