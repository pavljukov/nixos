# Архитектура конфигурации

## Принципы

- **Модульность**: каждая подсистема — отдельный модуль в `modules/` (система)
  или `home/` (пользователь). Хост подключает их из `hosts/x1-carbon/default.nix`.
- **Переносимость**: общесистемные модули не содержат привязок к конкретному
  железу, кроме `hardware-configuration.nix` и профиля nixos-hardware. Новый
  ноутбук добавляется как ещё один каталог в `hosts/` и запись в `flake.nix`.
- **Воспроизводимость**: версии входов зафиксированы в `flake.lock`.
- **Одна команда**: Home Manager подключён как модуль NixOS, поэтому системная и
  пользовательская конфигурации применяются одной `nixos-rebuild`.

## Входы flake

- `nixpkgs` — `nixos-26.11` (stable), основа всей системы;
- `nixpkgs-unstable` — точечно, через оверлей `pkgs.unstable`;
- `nixos-hardware` — профиль `lenovo-thinkpad-x1-7th-gen`;
- `home-manager` — `release-26.11`, `follows` системный nixpkgs;
- `dankMaterialShell` — DMS/Quickshell; собственный Qt-рантайм и бинарный кэш
  `nix-cache.duxlabs.dev` (подключён в `modules/core/nix.nix`).

## Слои рабочего стола

1. **Композитор** — Hyprland (Lua-конфигурация, API `hl.*`), запускается под
   UWSM как набор user units systemd. Конфигурация — `home/hyprland.nix` +
   `home/keybindings.nix`.
2. **Shell** — DMS (`home/dms.nix`): панель, трей, уведомления, launcher,
   управление звуком/сетью/яркостью/питанием, буфер обмена, lockscreen, idle.
   Заменяет waybar/swaync/rofi/hyprlock/hypridle — их отдельно не ставим.
3. **Вход** — greetd (`modules/desktop/greetd.nix`): автологин + tuigreet.

## Почему Lua, а не hyprlang

Hyprland 0.57 поддерживает только Lua-конфигурацию. Транслятор `settings`-DSL
Home Manager в этой версии некорректно обрабатывает старый hyprlang-синтаксис
(`$mod`, `exec-once`, строковые `bind`), поэтому конфигурация написана напрямую
на официальном API `hl.*` в `extraConfig`. Корректность проверена live-перезагрузкой
на работающей сессии (binds регистрируются, опции применяются).

## Карта модулей

См. раздел «Структура репозитория» в `README.md`. Пустые модули намеренно не
создаются: каждый файл несёт практическую нагрузку.
