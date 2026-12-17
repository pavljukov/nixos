{ pkgs, ... }:

let
  # Google Sans Flex — основной интерфейсный шрифт. В nixpkgs отсутствует,
  # поэтому собираем из официального релиза репозитория googlefonts (OFL-1.1).
  google-sans-flex = pkgs.stdenvNoCC.mkDerivation {
    pname = "google-sans-flex";
    version = "5.000";

    src = pkgs.fetchzip {
      url = "https://github.com/googlefonts/googlesans-flex/releases/download/v5.000/GoogleSansFlex-v5.000.zip";
      hash = "sha256-NkCK4oZtmkuVuMFnZiVMeJyG0zuy9Ew0sxUQXzA4oKY=";
      stripRoot = false;
    };

    installPhase = ''
      runHook preInstall
      mkdir -p "$out/share/fonts/truetype"
      # Имена файлов содержат скобки [..], поэтому используем -exec без
      # словоделения и глоббинга.
      find . -type f \( -iname '*.ttf' -o -iname '*.otf' \) \
        -exec install -Dm644 -t "$out/share/fonts/truetype" {} +
      runHook postInstall
    '';

    meta = {
      description = "Google Sans Flex variable font";
      license = pkgs.lib.licenses.ofl;
      platforms = pkgs.lib.platforms.all;
    };
  };
in
{
  fonts = {
    packages = with pkgs; [
      google-sans-flex # основной интерфейсный шрифт
      nerd-fonts.jetbrains-mono # моноширинный с иконками (терминал, редактор)
      noto-fonts # покрытие Unicode и кириллицы
      noto-fonts-cjk-sans # CJK
      noto-fonts-color-emoji # цветные emoji
    ];

    # Разумные значения по умолчанию для fontconfig.
    enableDefaultPackages = true;
    fontconfig.defaultFonts = {
      sansSerif = [ "Google Sans Flex" "Noto Sans" ];
      serif = [ "Noto Serif" ];
      monospace = [ "JetBrainsMono Nerd Font" "Noto Sans Mono" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };
}
