{ ... }:

{
  # PolicyKit нужен графическим приложениям и DMS для контролируемого
  # повышения прав (управление сетью, питанием и т.п.).
  security.polkit.enable = true;

  # rtkit позволяет PipeWire получать realtime-приоритет для низкой задержки звука.
  security.rtkit.enable = true;

  # Беспарольный sudo для основного пользователя сохранён (как в исходной
  # системе): он нужен для удалённого администрирования по SSH и для
  # неинтерактивной пересборки. Физический доступ защищён экраном блокировки,
  # поэтому компромисс допустим для персонального ноутбука.
  security.sudo = {
    enable = true;
    extraRules = [
      {
        users = [ "ipavlyukov" ];
        commands = [
          {
            command = "ALL";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
  };

  # Firewall включён. SSH оставляем открытым как канал восстановления.
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 22 ];
    # KDE Connect / GSConnect при необходимости можно добавить отдельно.
  };

  # SSH-доступ: только по ключам, без root-логина и без паролей.
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Хранилище пользовательских секретов для приложений (ключи, токены) —
  # GNOME Keyring, разблокируется PAM при входе.
  services.gnome.gnome-keyring.enable = true;
}
