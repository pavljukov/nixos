{ pkgs, ... }:

{
  # Основной пользователь ноутбука. Пароль задан вне Git (passwd на хосте),
  # в конфигурации паролей в открытом виде нет.
  users.users.ipavlyukov = {
    isNormalUser = true;
    description = "Ivan Pavlyukov";
    extraGroups = [
      "wheel" # sudo
      "networkmanager" # управление сетью
      "video" # яркость, камера
      "audio" # аудиоустройства
      "input" # устройства ввода
      "libvirtd" # виртуализация
      "kvm"
    ];
    # Пользовательская оболочка — Fish (настраивается в Home Manager).
    shell = pkgs.fish;
  };

  # Fish должен быть включён на уровне системы, иначе он не попадёт в
  # /etc/shells и не будет корректной login-оболочкой.
  programs.fish.enable = true;

  # Пароли управляются на хосте командой passwd, а не из Git.
  users.mutableUsers = true;
}
