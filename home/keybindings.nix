# Горячие клавиши Hyprland вынесены в отдельный файл (требование проекта).
# Это чистый фрагмент Lua на актуальном API Hyprland 0.57 (функции hl.*),
# который подключается из home/hyprland.nix в hyprland.lua.
#
# Основной модификатор — ALT. SUPER намеренно оставлен свободным.
''
  ----------------------------------------------------------------------
  -- ГОРЯЧИЕ КЛАВИШИ (основной модификатор — ALT)
  ----------------------------------------------------------------------
  local mod = "ALT"

  -- Приложения запускаются через `uwsm app`, чтобы попадать в systemd-scope
  -- пользовательской сессии (корректное завершение, cgroup, окружение).
  local terminal     = "uwsm app -- kitty"
  local fileManager  = "uwsm app -- nemo"
  local browser      = "uwsm app -- firefox"

  -- Запуск приложений и действия с окнами
  hl.bind(mod .. " + Return", hl.dsp.exec_cmd(terminal))
  hl.bind(mod .. " + E",      hl.dsp.exec_cmd(fileManager))
  hl.bind(mod .. " + B",      hl.dsp.exec_cmd(browser))
  hl.bind(mod .. " + Q",      hl.dsp.window.close())
  hl.bind(mod .. " + F",      hl.dsp.window.fullscreen())
  hl.bind(mod .. " + V",      hl.dsp.window.float({ action = "toggle" }))

  -- Компоненты DMS (launcher, блокировка, уведомления, буфер, системное меню)
  hl.bind(mod .. " + Space",  hl.dsp.exec_cmd("dms ipc call spotlight toggle"))
  hl.bind(mod .. " + L",      hl.dsp.exec_cmd("dms ipc call lock lock"))
  hl.bind(mod .. " + N",      hl.dsp.exec_cmd("dms ipc call notifications toggle"))
  hl.bind(mod .. " + C",      hl.dsp.exec_cmd("dms ipc call clipboard toggle"))
  hl.bind(mod .. " + Escape", hl.dsp.exec_cmd("dms ipc call powermenu toggle"))

  -- Переключение приложений
  hl.bind(mod .. " + Tab",         hl.dsp.window.cycle_next())
  hl.bind(mod .. " + SHIFT + Tab", hl.dsp.window.cycle_next({ previous = true }))

  -- Корректный выход из сессии -> возврат к greeter
  hl.bind(mod .. " + SHIFT + E", hl.dsp.exec_cmd("uwsm stop"))

  -- Фокус между окнами (Alt + стрелки)
  hl.bind(mod .. " + left",  hl.dsp.focus({ direction = "left" }))
  hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
  hl.bind(mod .. " + up",    hl.dsp.focus({ direction = "up" }))
  hl.bind(mod .. " + down",  hl.dsp.focus({ direction = "down" }))

  -- Перемещение окна (Alt + Shift + стрелки)
  hl.bind(mod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
  hl.bind(mod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
  hl.bind(mod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
  hl.bind(mod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

  -- Рабочие пространства 1..10 (Alt + цифра) и перенос окна (Alt + Shift + цифра)
  for i = 1, 10 do
    local key = i % 10 -- 10 -> клавиша 0
    hl.bind(mod .. " + " .. key,           hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key,   hl.dsp.window.move({ workspace = i }))
  end

  -- Перемещение и изменение размера окна мышью с зажатым ALT
  hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
  hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

  -- Снимки экрана: Print — весь экран в буфер, Shift+Print — выбранная область
  hl.bind("Print",         hl.dsp.exec_cmd("grim - | wl-copy"))
  hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | wl-copy"))

  ----------------------------------------------------------------------
  -- Аппаратные клавиши XF86 (работают и на заблокированном экране: locked)
  ----------------------------------------------------------------------
  hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
  hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
  hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
  hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })

  hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
  hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

  -- Подсветка клавиатуры ThinkPad
  hl.bind("XF86KbdBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -d '*kbd_backlight' set +1"), { locked = true })
  hl.bind("XF86KbdBrightnessDown", hl.dsp.exec_cmd("brightnessctl -d '*kbd_backlight' set 1-"), { locked = true })

  -- Управление воспроизведением музыки
  hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
  hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
  hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
  hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
''
