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

    # Агентные CLI-ассистенты для кодинга.
    claude-code    # Claude Code (Anthropic)
    codex          # OpenAI Codex CLI
  ];

  # direnv для автоматической загрузки per-project окружений.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
