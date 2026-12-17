# NixOS на ThinkPad X1 Carbon Gen 7

Декларативная конфигурация ноутбука Lenovo ThinkPad X1 Carbon Gen 7
(`20QD003LRT`) на базе NixOS, Nix Flakes и Home Manager.

## Целевая система

- операционная система: NixOS;
- управление конфигурацией: Nix Flakes;
- пользовательское окружение: Home Manager;
- аппаратная оптимизация: nixos-hardware;
- композитор: Hyprland;
- desktop shell: DMS / Quickshell;
- менеджер входа: greetd с автоматическим входом;
- терминал: Kitty;
- командная оболочка: Fish + Starship.

Hyprland, DMS, greetd и пользовательские приложения будут добавляться
последующими отдельными этапами и коммитами.

## Что сделано на первом этапе

1. По SSH собрана исходная информация о ноутбуке, NixOS, дисках, сети,
   systemd и текущей generation. Изменения во время разведки не выполнялись.
2. Существующая конфигурация из `/etc/nixos` перенесена в Git-репозиторий
   без изменения загрузчика, файловых систем, пользователя, локали, сети и SSH.
3. Создан `flake.nix` и зафиксированы версии входов в `flake.lock`:
   - `nixpkgs` из `nixos-unstable`;
   - `nixos-hardware` с профилем X1 Carbon Gen 7;
   - Home Manager, использующий тот же `nixpkgs`.
4. Подключён аппаратный профиль
   `nixos-hardware.nixosModules.lenovo-thinkpad-x1-7th-gen`. Он добавляет
   подходящие для модели настройки питания, охлаждения и устройств ввода.
   Дополнительно включён UPower, необходимый `throttled` и будущему DMS.
5. Home Manager встроен в NixOS generation для пользователя `ipavlyukov`;
   CLI `home-manager` явно установлен в его пользовательский профиль.
6. Включены команды `nix` и поддержка flakes в системной конфигурации.
7. Выполнены `nix flake check` и полная тестовая сборка
   `nixos-rebuild build`. Активная система на этом этапе не переключалась.

## Структура репозитория

- `flake.nix` — входы flake и сборка NixOS-конфигурации `nixos`;
- `flake.lock` — точные зафиксированные ревизии всех входов;
- `hosts/x1-carbon/configuration.nix` — системные настройки ноутбука;
- `hosts/x1-carbon/hardware-configuration.nix` — диски и модули оборудования,
  сгенерированные установщиком;
- `home/ipavlyukov.nix` — пользовательское окружение Home Manager;
- `.gitignore` — исключает создаваемую Nix ссылку `result`.

## Рабочий процесс после изменения конфигурации

Все команды выполняются из каталога `/home/ipavlyukov/nixos`.

### 1. Проверить flake без сборки

```console
nix flake check --no-build
```

### 2. Собрать систему без активации

```console
sudo nixos-rebuild build --flake .#nixos
```

Команда создаёт новую system closure и ссылку `result`, но не меняет текущую
запущенную систему.

### 3. Временно проверить конфигурацию

```console
sudo nixos-rebuild test --flake .#nixos
```

`test` активирует конфигурацию до перезагрузки, но не делает её загрузочной по
умолчанию. Для изменений сети, greetd и графической сессии сначала используется
именно этот режим с сохранённым SSH-доступом.

### 4. Сделать проверенную конфигурацию постоянной

```console
sudo nixos-rebuild switch --flake .#nixos
```

### 5. Проверить состояние после активации

```console
systemctl --failed
systemctl status sshd --no-pager
nixos-version
```

## Обновление входов

Посмотреть изменения входов и обновить `flake.lock`:

```console
nix flake update
nix flake check --no-build
sudo nixos-rebuild build --flake .#nixos
```

Обновление `flake.lock` фиксируется отдельным коммитом после успешной сборки.

## Откат

Вернуться к предыдущей generation из работающей системы:

```console
sudo nixos-rebuild switch --rollback
```

Если графическая сессия или загрузка не работают, в меню systemd-boot нужно
выбрать предыдущую NixOS generation. SSH остаётся включённым как дополнительный
канал восстановления.

## Важные правила

- `system.stateVersion` и `home.stateVersion` не меняются при обновлении пакетов;
- секреты, пароли и ключи не добавляются в Git и Nix store открытым текстом;
- `hardware-configuration.nix` не редактируется вручную без необходимости;
- каждый законченный этап проверяется сборкой и фиксируется отдельным коммитом;
- сетевые настройки, firewall и greetd сначала активируются через `test`.
