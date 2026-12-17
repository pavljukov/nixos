{
  description = "Конфигурация NixOS для Lenovo ThinkPad X1 Carbon Gen 7";

  inputs = {
    # Основной набор пакетов и модулей NixOS. Ветка unstable нужна для
    # актуальных версий Hyprland, Quickshell и DMS на следующих этапах.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Готовые аппаратные настройки для ThinkPad: питание, TrackPoint,
    # температурные ограничения и другие особенности конкретной модели.
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    # Home Manager управляет пользовательскими программами и dotfiles.
    # follows гарантирует, что NixOS и Home Manager используют один nixpkgs.
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ nixpkgs, nixos-hardware, home-manager, ... }: {
    # Имя nixos используется в командах вида: --flake .#nixos
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      # Делаем flake inputs доступными будущим модулям через аргумент inputs.
      specialArgs = { inherit inputs; };

      modules = [
        # Аппаратный профиль именно для ThinkPad X1 Carbon седьмого поколения.
        nixos-hardware.nixosModules.lenovo-thinkpad-x1-7th-gen

        # Основная системная конфигурация этого ноутбука.
        ./hosts/x1-carbon/configuration.nix

        # Встраиваем Home Manager в общую NixOS generation.
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            # Используем системный pkgs и устанавливаем пользовательские пакеты
            # через стандартный NixOS user environment.
            useGlobalPkgs = true;
            useUserPackages = true;

            # При конфликте с существующим dotfile Home Manager сохранит копию.
            backupFileExtension = "hm-backup";

            # Подключаем профиль основного пользователя ноутбука.
            users.ipavlyukov = import ./home/ipavlyukov.nix;
          };
        }
      ];
    };
  };
}
