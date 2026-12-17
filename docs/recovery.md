# Восстановление

## Откат из работающей системы

```console
sudo nixos-rebuild switch --rollback
# или выбрать конкретное поколение:
sudo nix-env --list-generations -p /nix/var/nix/profiles/system
sudo nixos-rebuild switch --rollback   # на одно назад
```

## Откат через загрузчик

Если система не загружается или ломается графика — в меню systemd-boot (клавиша
пробел/стрелки при загрузке) выбрать предыдущее поколение NixOS. Все поколения
остаются загрузочными (ограничено 10 в `modules/core/boot.nix`).

## Доступ в TTY

`greetd` работает на отдельном VT. Переключение на текстовую консоль:
`Ctrl+Alt+F2` … `F6`. Вход по логину/паролю, далее доступны `nixos-rebuild`,
`journalctl`, редакторы.

## SSH как канал восстановления

SSH включён (ключи, порт 22). Если графическая сессия сломана, можно войти
удалённо и выполнить `rebuild-test` / `rollback`.

## Если сломалась графическая сессия / автоблокировка

- Войти по SSH или в TTY.
- Проверить службы: `systemctl --failed`, `systemctl --user status dms.service`,
  `journalctl --user -u dms-lock-on-start.service`.
- Временно применить исправление: `rebuild-test`.
- При неподтверждённой блокировке сессия сама возвращается к greeter —
  войдите через tuigreet.

## Резервные копии

Перед крупными изменениями создаются бэкапы в `/home/ipavlyukov/backups`
(git bundle репозитория, патч рабочего дерева, архив dotfiles).

## Полная переустановка на другом оборудовании

1. Установить NixOS, сгенерировать `hardware-configuration.nix`.
2. Клонировать репозиторий, заменить `hosts/<host>/hardware-configuration.nix`.
3. При необходимости заменить/добавить аппаратный профиль nixos-hardware и
   host в `flake.nix`.
4. `sudo nixos-rebuild switch --flake .#<host>`.
5. Задать пароль пользователя (`passwd`) и локальный `git config user.email`.
