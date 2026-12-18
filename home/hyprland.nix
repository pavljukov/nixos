{ ... }:

let
  # Горячие клавиши в отдельном файле (чистый Lua-фрагмент).
  keybinds = import ./keybindings.nix;
in
{
  wayland.windowManager.hyprland = {
    enable = true;

    # Hyprland и портал ставит системный модуль programs.hyprland, поэтому в
    # Home Manager пакеты не дублируем (иначе будет конфликт).
    package = null;
    portalPackage = null;

    # Жизненным циклом сессии управляет UWSM, поэтому systemd-интеграцию самого
    # Home Manager отключаем.
    systemd.enable = false;

    # Формат конфигурации — Lua (Hyprland 0.57 поддерживает только его; при
    # stateVersion 26.11 configType по умолчанию уже "lua"). Транслятор
    # settings-DSL в этой версии некорректно обрабатывает hyprlang-синтаксис,
    # поэтому пишем конфигурацию напрямую на официальном API hl.* в extraConfig.
    settings = { };

    extraConfig = ''
      ----------------------------------------------------------------------
      -- МОНИТОРЫ: автоопределение режима и масштаба (встроенный 4K-дисплей).
      ----------------------------------------------------------------------
      hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

      -- Размер курсора (тема курсора задаётся в home/theme.nix).
      hl.env("XCURSOR_SIZE", "24")
      hl.env("HYPRCURSOR_SIZE", "24")

      ----------------------------------------------------------------------
      -- ВВОД: раскладки US/RU, переключение по Caps Lock (требование проекта).
      ----------------------------------------------------------------------
      hl.config({
        input = {
          kb_layout = "us,ru",
          kb_options = "grp:caps_toggle",
          numlock_by_default = true,
          follow_mouse = 1,
          sensitivity = 0,
          touchpad = {
            natural_scroll = true,
            tap_to_click = true,
            disable_while_typing = true,
          },
        },

        ------------------------------------------------------------------
        -- ВНЕШНИЙ ВИД: Catppuccin Macchiato, акцент Flamingo (#f0c6c6).
        ------------------------------------------------------------------
        general = {
          gaps_in = 5,
          gaps_out = 10,
          border_size = 2,
          layout = "dwindle",
          resize_on_border = true,
          col = {
            active_border = "rgba(f0c6c6ff)",   -- Flamingo
            inactive_border = "rgba(363a4faa)",  -- Surface0
          },
        },

        decoration = {
          rounding = 10,
          active_opacity = 1.0,
          inactive_opacity = 1.0,
          blur = {
            enabled = true,
            size = 6,
            passes = 2,
            new_optimizations = true,
          },
          shadow = {
            enabled = true,
            range = 12,
            render_power = 3,
            color = "rgba(00000055)",
          },
        },

        animations = { enabled = true },

        dwindle = { preserve_split = true },

        misc = {
          disable_hyprland_logo = true,
          disable_splash_rendering = true,
          focus_on_activate = true,
        },

        -- Переменная частота кадров (экономия энергии). В Hyprland 0.57 ключ
        -- переехал из misc в debug (misc.vfr больше не существует).
        debug = {
          vfr = true,
        },

        -- 3-пальцевый свайп по тачпаду переключает рабочие пространства.
        gestures = { },
      })

      -- Жест переключения рабочих пространств (API жестов Hyprland 0.57).
      hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

      ----------------------------------------------------------------------
      -- ПРАВИЛА ОКОН
      ----------------------------------------------------------------------
      hl.window_rule({ match = { class = "^(pavucontrol)$" }, float = true })
      hl.window_rule({ match = { class = "^(nm-connection-editor)$" }, float = true })
      hl.window_rule({ match = { class = "^(blueman-manager)$" }, float = true })
      hl.window_rule({ match = { class = "^(org\\.gnome\\.Calculator)$" }, float = true })
      hl.window_rule({ match = { class = "^(firefox)$", title = "^(Picture-in-Picture)$" }, float = true, pin = true })
      hl.window_rule({ match = { class = "^(xdg-desktop-portal-gtk)$" }, float = true })

      ----------------------------------------------------------------------
      -- ПРИВЯЗКА ПРИЛОЖЕНИЙ К РАБОЧИМ СТОЛАМ
      -- "silent" — окно открывается на целевом столе, не переключая фокус.
      -- Классы окон проверены эмпирически (hyprctl clients) на Wayland.
      ----------------------------------------------------------------------
      hl.window_rule({ name = "ws-firefox",  match = { class = "^(firefox)$" },                 workspace = "1 silent" })
      hl.window_rule({ name = "ws-telegram", match = { class = "^(org\\.telegram\\.desktop)$" }, workspace = "2 silent" })
      hl.window_rule({ name = "ws-slack",    match = { class = "^(slack)$" },                    workspace = "2 silent" })
      hl.window_rule({ name = "ws-kitty",    match = { class = "^(kitty)$" },                    workspace = "3 silent" })
      hl.window_rule({ name = "ws-vscode",   match = { class = "^(codium)$" },                   workspace = "4 silent" })

      ----------------------------------------------------------------------
      -- АВТОЗАПУСК ПРИЛОЖЕНИЙ (однократно при старте сессии Hyprland)
      -- Окна распределяются по рабочим столам правилами выше. Запуск через
      -- `uwsm app` — корректное systemd-скоупирование приложений в сессии.
      ----------------------------------------------------------------------
      hl.on("hyprland.start", function()
        hl.exec_cmd("uwsm app -- firefox.desktop")
        hl.exec_cmd("uwsm app -- org.telegram.desktop.desktop")
        hl.exec_cmd("uwsm app -- slack.desktop")
        hl.exec_cmd("uwsm app -- kitty.desktop")
        hl.exec_cmd("uwsm app -- codium.desktop")
      end)

      -- Слои DMS/Quickshell не анимируем, чтобы панель и оверлеи не мерцали.
      hl.layer_rule({ match = { namespace = "^(quickshell)$" }, no_anim = true })
      hl.layer_rule({ match = { namespace = "^dms:.*" }, no_anim = true })

      ${keybinds}
    '';
  };
}
