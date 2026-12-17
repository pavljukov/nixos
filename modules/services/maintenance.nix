{ ... }:

{
  # TRIM для SSD (WDC SN730) — периодическая оптимизация флеш-памяти.
  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  # SMART-мониторинг диска.
  services.smartd = {
    enable = true;
    autodetect = true;
  };
}
