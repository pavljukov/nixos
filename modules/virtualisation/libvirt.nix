{ pkgs, ... }:

{
  # KVM / QEMU / libvirt. ВНИМАНИЕ: на этом ноутбуке аппаратная виртуализация
  # (Intel VT-x) в текущей прошивке ОТКЛЮЧЕНА (флаг vmx отсутствует, /dev/kvm
  # нет). Пакеты и службы устанавливаются декларативно и заработают с KVM-
  # ускорением сразу после включения VT-x в UEFI (Security -> Virtualization).
  # До этого QEMU может работать в режиме программной эмуляции (TCG), медленнее.
  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = false;
      swtpm.enable = true; # виртуальный TPM для гостевых ОС
      # UEFI-прошивка (OVMF) для гостей теперь доступна по умолчанию.
    };
  };

  # Графическое управление виртуальными машинами.
  programs.virt-manager.enable = true;

  # USB-проброс и прочее для virt-manager.
  virtualisation.spiceUSBRedirection.enable = true;

  environment.systemPackages = with pkgs; [
    virt-viewer
    virtiofsd
  ];
}
