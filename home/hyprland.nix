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

      ----------------------------------------------------------------------
      -- 10 ПОСТОЯННЫХ РАБОЧИХ СТОЛОВ (создаются сразу при старте сессии).
      ----------------------------------------------------------------------
      for id = 1, 10 do
        hl.workspace_rule({ workspace = tostring(id), persistent = true })
      end

      ----------------------------------------------------------------------
      -- ПОВЕДЕНИЕ ПРИ ПОДКЛЮЧЕНИИ ВНЕШНЕГО МОНИТОРА (перенесено с основной
      -- машины). Столы 1–9 переезжают на внешний монитор (приоритет
      -- DisplayPort), стол 10 остаётся на встроенной панели ноутбука.
      -- Реакция на hotplug: hyprland.start / config.reloaded /
      -- monitor.layout_changed / workspace.created.
      ----------------------------------------------------------------------
      do
        -- Точное описание внешнего монитора из `hyprctl monitors` (опционально).
        local preferred_external_description = nil
        local panel_workspace = 10
        local previous_primary
        local update_timer

        local function is_internal(monitor)
          return monitor.name:match("^eDP") or monitor.name:match("^LVDS") or monitor.name:match("^DSI")
        end

        local function external_priority(monitor)
          if monitor.description == preferred_external_description then
            return 0
          end
          return monitor.name:match("^DP%-") and 1 or 2
        end

        local function select_monitors()
          local monitors = hl.get_monitors()
          table.sort(monitors, function(a, b)
            return a.name < b.name
          end)

          local panel, external
          for _, monitor in ipairs(monitors) do
            if monitor.enabled and not monitor.is_mirror then
              if is_internal(monitor) then
                panel = panel or monitor
              elseif not external or external_priority(monitor) < external_priority(external) then
                external = monitor
              end
            end
          end
          return external or panel, panel and external and panel or nil
        end

        local function apply_workspace_layout()
          local primary, panel = select_monitors()
          if not primary then
            previous_primary = nil
            return
          end

          local focused = hl.get_active_monitor()
          local primary_changed = previous_primary ~= primary.name
          previous_primary = primary.name

          for _, workspace in ipairs(hl.get_workspaces()) do
            local source = workspace.monitor
            local target = primary
            if panel and workspace.id == panel_workspace then
              target = panel
            end

            -- Третий независимый выход требует собственного видимого стола.
            local extra_output_needs_workspace = source and source.name ~= primary.name
              and (not panel or source.name ~= panel.name)
              and source.active_workspace and source.active_workspace.id == workspace.id
              and not (panel and workspace.id == panel_workspace)
            if not workspace.special and not extra_output_needs_workspace
              and (not source or source.name ~= target.name) then
              hl.dispatch(hl.dsp.workspace.move({ workspace = workspace, monitor = target.name }))
            end
          end

          -- Фокус на пустой стол создаёт его. Восстанавливаем фокус после выбора 10.
          local panel_active = panel and panel.active_workspace
          local select_panel_workspace = panel and (not panel_active or panel_active.id ~= panel_workspace)
          if select_panel_workspace then
            hl.dispatch(hl.dsp.focus({ monitor = panel.name }))
            hl.dispatch(hl.dsp.focus({ workspace = tostring(panel_workspace) }))
          end

          if primary_changed and (select_panel_workspace or not focused or focused.name ~= primary.name) then
            hl.dispatch(hl.dsp.focus({ monitor = primary.name }))
          elseif select_panel_workspace and focused and focused.name ~= panel.name then
            hl.dispatch(hl.dsp.focus({ monitor = focused.name }))
          end
        end

        local function schedule_update()
          if update_timer then
            return
          end
          -- Ждём завершения изменений выходов и столов внутри Hyprland.
          update_timer = hl.timer(function()
            update_timer = nil
            apply_workspace_layout()
          end, { timeout = 100, type = "oneshot" })
        end

        hl.on("hyprland.start", schedule_update)
        hl.on("config.reloaded", schedule_update)
        hl.on("monitor.layout_changed", schedule_update)
        hl.on("workspace.created", schedule_update)
      end

      ${keybinds}
    '';
  };
}
