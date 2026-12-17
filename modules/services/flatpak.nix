{ pkgs, ... }:

{
  # Flatpak для приложений, которых нет или неудобно держать в nixpkgs.
  services.flatpak.enable = true;

  # Декларативно и идемпотентно добавляем репозиторий Flathub после установки
  # flatpak. Сами приложения ставятся пользователем по необходимости.
  systemd.services.flatpak-add-flathub = {
    description = "Добавить репозиторий Flathub";
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    path = [ pkgs.flatpak ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      flatpak remote-add --if-not-exists flathub \
        https://dl.flathub.org/repo/flathub.flatpakrepo
    '';
  };
}
