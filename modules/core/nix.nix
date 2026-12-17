{ ... }:

{
  nix.settings = {
    # Современный интерфейс Nix и поддержка flakes.
    experimental-features = [ "nix-command" "flakes" ];

    # Автоматическая оптимизация Nix Store (дедупликация жёсткими ссылками).
    auto-optimise-store = true;

    # Доверенные пользователи для управления подстановщиками.
    trusted-users = [ "root" "ipavlyukov" ];

    # Бинарный кэш DMS/Dux, чтобы не собирать Quickshell-рантайм из исходников.
    extra-substituters = [ "https://nix-cache.duxlabs.dev" ];
    extra-trusted-public-keys = [
      "dux-1:lrBykuzHKu9F6WsCbK83C9/uOrfqUY1kflRZtrUcMF0="
    ];

    # Разрешаем flake из нашей конфигурации использовать свои nixConfig-кэши.
    accept-flake-config = true;
  };

  # Автоматическая очистка старых поколений с разумным сроком хранения.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Периодическая оптимизация стора в дополнение к auto-optimise-store.
  nix.optimise = {
    automatic = true;
    dates = [ "weekly" ];
  };

  # Разрешаем несвободные пакеты (прошивки, драйверы, некоторые приложения).
  nixpkgs.config.allowUnfree = true;

  # nix-ld позволяет запускать динамически слинкованные сторонние бинарники
  # (например, из скачанных SDK) без ручной сборки их окружения.
  programs.nix-ld.enable = true;
}
