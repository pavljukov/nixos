{ pkgs, ... }:

{
  # Единое оформление GTK/Qt — Catppuccin Macchiato, акцент Flamingo.
  gtk = {
    enable = true;
    theme = {
      name = "catppuccin-macchiato-flamingo-standard";
      package = pkgs.catppuccin-gtk.override {
        accents = [ "flamingo" ];
        variant = "macchiato";
        size = "standard";
      };
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.catppuccin-papirus-folders.override {
        flavor = "macchiato";
        accent = "flamingo";
      };
    };
    cursorTheme = {
      name = "catppuccin-macchiato-dark-cursors";
      package = pkgs.catppuccin-cursors.macchiatoDark;
      size = 24;
    };
  };

  # Курсор для Wayland/Hyprland и XWayland.
  home.pointerCursor = {
    enable = true;
    name = "catppuccin-macchiato-dark-cursors";
    package = pkgs.catppuccin-cursors.macchiatoDark;
    size = 24;
    gtk.enable = true;
    hyprcursor.enable = true;
  };

  # Qt следует системной теме и использует GTK-оформление.
  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };

  # Тёмная тема для приложений, уважающих prefers-color-scheme.
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
}
