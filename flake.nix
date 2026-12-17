{
  description = "Персональная рабочая станция NixOS — Lenovo ThinkPad X1 Carbon Gen 7";

  inputs = {
    # Стабильная ветка NixOS 26.11 — основа всей системы (требование проекта:
    # не использовать nixos-unstable для всей системы).
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Отдельный вход unstable подключается точечно, только для конкретных
    # пакетов, которым нужна более свежая версия. По умолчанию не используется.
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Аппаратные профили. Для X1 Carbon Gen 7 даёт питание, TrackPoint и прочее.
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    # Home Manager управляет пользовательским окружением. release-26.11 совпадает
    # с системным nixpkgs, чтобы избежать рассинхронизации версий.
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # DMS (Dux Modular Shell, бывший DankMaterialShell) — desktop shell на
    # Quickshell. Flake собирает собственный Qt-рантайм; бинарный кэш
    # nix-cache.duxlabs.dev задан в nixConfig самого flake и в modules/core/nix.nix.
    # Namespace входов НЕ переопределяем на наш nixpkgs — иначе кэш промахнётся.
    dankMaterialShell.url = "github:AvengeMedia/DankMaterialShell";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      nixos-hardware,
      home-manager,
      dankMaterialShell,
      ...
    }:
    let
      system = "x86_64-linux";

      # Оверлей делает доступным pkgs.unstable для точечного использования
      # свежих пакетов из nixos-unstable внутри обычной конфигурации.
      overlayUnstable = final: _prev: {
        unstable = import nixpkgs-unstable {
          inherit (final) system;
          config.allowUnfree = true;
        };
      };
    in
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        inherit system;

        # Flake inputs доступны всем модулям через аргумент inputs.
        specialArgs = { inherit inputs; };

        modules = [
          { nixpkgs.overlays = [ overlayUnstable ]; }

          # Аппаратный профиль ThinkPad X1 Carbon 7-го поколения.
          nixos-hardware.nixosModules.lenovo-thinkpad-x1-7th-gen

          # Системная конфигурация хоста (подключает все modules/*).
          ./hosts/x1-carbon/default.nix

          # Home Manager как модуль NixOS: всё применяется одной nixos-rebuild.
          # DMS подключается через homeModules внутри home/dms.nix.
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hm-backup";
              extraSpecialArgs = { inherit inputs; };
              users.ipavlyukov = import ./home/default.nix;
            };
          }
        ];
      };
    };
}
