{ ... }:

let
  flake = "/home/ipavlyukov/nixos";
in
{
  # Fish — пользовательская оболочка. Starship настраивается отдельно.
  programs.fish = {
    enable = true;

    shellAbbrs = {
      # Расширенный вывод списка файлов.
      ll = "eza -lah --git --group-directories-first";
      la = "eza -a";
      ls = "eza --group-directories-first";
    };

    shellAliases = {
      # Пересборка и применение конфигурации.
      rebuild = "sudo nixos-rebuild switch --flake ${flake}#nixos";
      # Временное применение конфигурации (до перезагрузки).
      rebuild-test = "sudo nixos-rebuild test --flake ${flake}#nixos";
      # Сборка без применения.
      rebuild-build = "sudo nixos-rebuild build --flake ${flake}#nixos";
      # Просмотр поколений системы.
      generations = "sudo nix-env --list-generations -p /nix/var/nix/profiles/system";
      # Откат конфигурации к предыдущему поколению.
      rollback = "sudo nixos-rebuild switch --rollback";
      # Обновление зависимостей flake без автоматического применения.
      flake-update = "nix flake update --flake ${flake}";
    };

    interactiveShellInit = ''
      # Не показывать приветствие Fish.
      set -g fish_greeting
    '';
  };
}
