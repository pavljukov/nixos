# NixOS Workstation — ThinkPad X1 Carbon Gen 7

Полностью декларативная персональная рабочая станция на NixOS: Nix Flakes +
Home Manager, композитор Hyprland (Lua, 0.57), desktop shell DMS (Dux Modular
Shell на Quickshell), вход через greetd с автологином и немедленной блокировкой.

Оборудование: Lenovo ThinkPad X1 Carbon Gen 7 (`20QD003LRT`), Intel Core
i7-8565U, 16 ГБ, Intel UHD 620, Intel Wireless-AC 9560, NVMe WD SN730, 4K-дисплей.

## Технологический стек

| Компонент | Решение |
|---|---|
| ОС | NixOS 26.11 (stable) |
| Конфигурация | Nix Flakes |
| Пользовательское окружение | Home Manager (как модуль NixOS) |
| Аппаратный профиль | nixos-hardware (lenovo-thinkpad-x1-7th-gen) |
| Композитор | Hyprland + UWSM (конфигурация на Lua) |
| Desktop shell | DMS / Quickshell |
| Основной модификатор | **ALT** |
| Вход | greetd (автологин + tuigreet как fallback) |
| Блокировка | встроенный lockscreen DMS (Wayland session lock) + немедленная блокировка |
| Терминал | Kitty |
| Оболочка | Fish + Starship |
| Файловый менеджер | Nemo |
| Звук | PipeWire + WirePlumber |
| Сеть | NetworkManager |
| Энергопитание | power-profiles-daemon (по умолчанию Balanced) |
| Прошивки | fwupd |
| Доп. приложения | Flatpak + Flathub |
| Виртуализация | KVM / QEMU / libvirt |
| Шрифты | Google Sans Flex + JetBrains Mono Nerd Font |
| Тема | Catppuccin Macchiato, акцент Flamingo |
| Хранение | GitHub (`pavljukov/nixos`) |

## Структура репозитория

```
flake.nix                       входы flake и сборка конфигурации `nixos`
hosts/x1-carbon/
  default.nix                   точка входа хоста, подключает все модули
  hardware-configuration.nix    сгенерировано установщиком (не править вручную)
modules/
  core/        boot, nix, locale, users, security
  hardware/    graphics (VA-API), power (80% заряда), firmware, bluetooth
  desktop/     hyprland, greetd, dms (PAM), audio, fonts, portals
  services/    networking, flatpak, printing, maintenance (TRIM/SMART)
  virtualisation/ libvirt
  packages/    system, development
home/
  default.nix  hyprland, keybindings, dms, kitty, fish, starship, git,
               packages, theme
docs/          architecture, keybindings, security, recovery, maintenance
```

## Рабочий процесс

Все команды — из каталога `/home/ipavlyukov/nixos`. Удобные псевдонимы Fish:

| Псевдоним | Действие |
|---|---|
| `rebuild` | `nixos-rebuild switch` (применить) |
| `rebuild-test` | `nixos-rebuild test` (временно, до перезагрузки) |
| `rebuild-build` | `nixos-rebuild build` (собрать без применения) |
| `generations` | список поколений системы |
| `rollback` | откат к предыдущему поколению |
| `flake-update` | обновить `flake.lock` |
| `ll` | расширенный список файлов |

Безопасный порядок для рискованных изменений (сеть, greetd, сессия):

```console
rebuild-build   # собрать и проверить
rebuild-test    # применить временно, проверить SSH и сервисы
rebuild         # сделать постоянным только после успешной проверки
```

## Откат

```console
rollback                               # из работающей системы
sudo nixos-rebuild switch --rollback
```

Если графика или загрузка не работают — в меню systemd-boot выбрать предыдущее
поколение. SSH остаётся как дополнительный канал восстановления; TTY доступны.
Подробнее — `docs/recovery.md`.

## Безопасность входа

Сценарий загрузки: автологин основного пользователя → подготовка сессии
Hyprland и DMS → **немедленная блокировка** встроенным lockscreen DMS
(Wayland session lock) с подтверждением состояния (`sessionLock.secure`). Если
блокировку не удаётся подтвердить, сессия безопасно завершается с возвратом к
greeter, требующему аутентификации. Подробности и ограничения —
`docs/security.md`.

## Важные правила

- `system.stateVersion` / `home.stateVersion` не меняются при обновлении пакетов;
- пароли, ключи и личный e-mail не хранятся в репозитории;
- `hardware-configuration.nix` не редактируется вручную;
- каждый законченный этап проверяется сборкой и фиксируется отдельным коммитом.
