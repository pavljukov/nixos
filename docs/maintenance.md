# Обслуживание

## Повседневные команды (псевдонимы Fish)

| Команда | Действие |
|---|---|
| `rebuild` | применить конфигурацию |
| `rebuild-test` | временно применить (до перезагрузки) |
| `rebuild-build` | собрать без применения |
| `generations` | список поколений |
| `rollback` | откат на поколение назад |
| `flake-update` | обновить `flake.lock` |

## Обновление системы

```console
cd ~/nixos
flake-update            # обновить входы
rebuild-build           # собрать и убедиться, что всё собирается
rebuild                 # применить
```

Обновление `flake.lock` фиксируется отдельным коммитом после успешной сборки.

## Автоматическое обслуживание (декларативно)

- Сборка мусора Nix: еженедельно, хранение 30 дней (`modules/core/nix.nix`).
- Оптимизация Nix Store: `auto-optimise-store` + еженедельная `nix.optimise`.
- TRIM SSD: еженедельно (`services.fstrim`).
- SMART-мониторинг диска: `services.smartd`.
- Журнал systemd ограничен 500 МБ (`modules/core/boot.nix`).
- Обновление прошивок: `fwupd` (`fwupdmgr refresh && fwupdmgr update`).
- Поколений загрузчика: не более 10.

## Энергопитание

- Профили: `powerprofilesctl list` / `set balanced|power-saver|performance`.
  По умолчанию Balanced (`modules/hardware/power.nix`).
- Порог заряда аккумулятора: 80% (служба `battery-charge-threshold`).
- Анализ энергопотребления: `sudo powertop`.

## Flatpak

```console
flatpak remote-list           # flathub добавлен декларативно
flatpak install flathub <app>
flatpak update
```

## Диагностика

```console
systemctl --failed
systemctl --user status dms.service
journalctl -b -p err
nixos-version
vainfo                        # проверка VA-API (аппаратное декодирование)
```
