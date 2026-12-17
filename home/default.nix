{ inputs, ... }:

{
  imports = [
    # DMS (Dux Modular Shell) как модуль Home Manager.
    inputs.dankMaterialShell.homeModules.dank-material-shell

    # Пользовательские модули.
    ./theme.nix
    ./hyprland.nix
    ./dms.nix
    ./kitty.nix
    ./fish.nix
    ./starship.nix
    ./git.nix
    ./packages.nix
  ];

  home = {
    username = "ipavlyukov";
    homeDirectory = "/home/ipavlyukov";

    # Версия совместимости пользовательских данных; не версия пакетов.
    stateVersion = "26.11";
  };

  # Служебные файлы интеграции Home Manager.
  programs.home-manager.enable = true;
}
