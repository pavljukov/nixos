{ pkgs, ... }:

{
  # Печать через CUPS.
  services.printing = {
    enable = true;
    drivers = [ pkgs.gutenprint pkgs.hplip ];
  };

  # Обнаружение сетевых принтеров и сканеров (mDNS/Avahi).
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
}
