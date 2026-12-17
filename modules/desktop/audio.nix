{ ... }:

{
  # PipeWire + WirePlumber — единый современный аудиостек.
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # Отключаем устаревший PulseAudio (его заменяет pipewire-pulse).
  services.pulseaudio.enable = false;
}
