{ pkgs, ... }:

{
  # Инструменты разработки. Для изолированных окружений предпочтительны
  # per-project devShell через direnv/nix, здесь — общий базовый набор.
  environment.systemPackages = with pkgs; [
    gcc
    gnumake
    python3
    nodejs
    go
    rustup
    gdb
    just
  ];

  # direnv для автоматической загрузки per-project окружений.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
