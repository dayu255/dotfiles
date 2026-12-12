{
  pkgs,
  username,
  ...
}:
{
  networking.hostName = "shiratama"; # Define your hostname.

  imports = [
    # Font
    ../../nixos/modules/font/font.nix
    # Bluetooth
    ../../nixos/modules/bluetooth/bluetooth.nix
    # Desktop
    ../../nixos/modules/sddm/sddm.nix
    ../../nixos/modules/hyprland/hyprland.nix
    ../../nixos/modules/plasma/plasma.nix
    # Nvidia
    ../../nixos/modules/nvidia/nvidia.nix
  ];
  # Use stable linux kernel.
  boot.kernelPackages = pkgs.linuxPackages;

  # Bootloader.
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  # Zram
  zramSwap = {
    enable = true;
    algorithm = "lz4";
    memoryPercent = 50;
    priority = 100;
  };

  # Enable networking
  networking.networkmanager.enable = true;

  # mDNS
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Enables wireless support via wpa_supplicant.
  #networking.wireless.enable = true;

  # X-window System
  services.xserver.enable = true;
  services.xserver.exportConfiguration = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "jp";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;

    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Suspend when close lid
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
  };

  # 起動ごとに変わるcard番号ではなく、PCIアドレスでGPUを識別する。
  services.udev.extraRules = ''
    SUBSYSTEM=="drm", KERNEL=="card[0-9]*", KERNELS=="0000:00:02.0", SYMLINK+="dri/intel-igpu"
    SUBSYSTEM=="drm", KERNEL=="card[0-9]*", KERNELS=="0000:02:00.0", SYMLINK+="dri/nvidia-dgpu"
  '';

  boot.extraModulePackages = with pkgs; [
    # 仮想ビデオデバイス
    linuxPackages.v4l2loopback
  ];
  boot.kernelModules = [ "v4l2loopback" ];
  boot.extraModprobeConfig = ''
    options v4l2loopback devices=1 video_nr=1 card_label="OBS Virtual Camera" exclusive_caps=1
  '';

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.${username} = {
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "video"
    ];
    shell = pkgs.zsh;
  };
  programs.zsh.enable = true;

  environment.systemPackages = with pkgs; [
    ccid
    opensc

    # SDDMの壁紙の設定
    (writeTextDir "share/sddm/themes/breeze/theme.conf.user" ''
      [General]
      background="${../../assets/flower.png}"
    '')
  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
