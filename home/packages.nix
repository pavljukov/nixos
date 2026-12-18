{ pkgs, ... }:

let
  # VSCodium с магазином расширений Microsoft Visual Studio Marketplace.
  # По умолчанию VSCodium использует Open VSX; патчим product.json, подставляя
  # extensionsGallery официального магазина (чтобы ставить любые расширения).
  vscodium-market = pkgs.vscodium.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.jq ];
    postInstall = (old.postInstall or "") + ''
      product="$out/lib/vscode/resources/app/product.json"
      tmp="$(mktemp)"
      jq '.extensionsGallery = {
        serviceUrl: "https://marketplace.visualstudio.com/_apis/public/gallery",
        itemUrl: "https://marketplace.visualstudio.com/items",
        cacheUrl: "https://vscode.blob.core.windows.net/gallery/index"
      }' "$product" > "$tmp"
      mv "$tmp" "$product"
    '';
  });
in
{
  # Пользовательские приложения и инструменты. Системные утилиты — в
  # modules/packages/*. Здесь — то, что относится к рабочему окружению.
  home.packages = with pkgs; [
    # Файловый менеджер (требование проекта: Nemo).
    nemo-with-extensions

    # Браузер.
    firefox

    # Мессенджеры.
    slack              # Slack Desktop
    telegram-desktop   # Telegram Desktop

    # Редактор кода: VSCodium + магазин Microsoft (определён в let выше).
    vscodium-market

    # Wayland-инструменты (скриншоты, буфер обмена, яркость, медиа).
    grim
    slurp
    wl-clipboard
    brightnessctl
    playerctl
    libnotify

    # Повседневные утилиты.
    eza
    bat
    fd
    ripgrep
    fzf
    btop
    fastfetch
    unzip
    p7zip

    # Просмотр изображений и документов.
    imv
    evince
  ];

  # XDG user dirs (Documents, Pictures и т.п.) для корректной работы приложений.
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };
}
