{ ... }:

{
  # Kitty — основной Wayland-терминал. Тема Catppuccin Macchiato, шрифт
  # JetBrainsMono Nerd Font.
  programs.kitty = {
    enable = true;
    themeFile = "Catppuccin-Macchiato";
    font = {
      name = "JetBrainsMono Nerd Font";
      size = 11;
    };
    settings = {
      confirm_os_window_close = 0;
      enable_audio_bell = false;
      background_opacity = "0.95";
      window_padding_width = 8;
      scrollback_lines = 10000;
      cursor_trail = 1;
    };
  };
}
