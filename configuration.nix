# The weaselway NixOS-WSL system. Edit it and run `sudo nixos-rebuild switch`.
{ pkgs, ... }:

{
  nixpkgs.hostPlatform = "x86_64-linux";
  time.timeZone = "Asia/Shanghai";

  wsl.enable = true;
  # uid 1000: WSL only wires up /run/user/1000.
  wsl.defaultUser = "pp";
  # Change it with `passwd`. GNOME has no lock screen without gdm.
  users.users.pp.initialPassword = "55";

  weaselway.enable = true;
  weaselway.session = "custom";
  # The GPU to render on, by a substring of its name.
  # weaselway.adapter = "nvidia";
  # Let the desktop lock and turn off the screen on idle, not only Windows.
  # weaselway.idle.leaveToWindows = false;

  # GNOME, without a display manager: ww-start-session does its job.
  services.desktopManager.gnome.enable = false;
  services.displayManager.gdm.enable = false;

  # WSL configures the network. GNOME turns on NetworkManager and with it
  # wpa_supplicant, which fails in WSL and fails every nixos-rebuild switch.
  networking.networkmanager.enable = false;
  networking.wireless.enable = false;

  # No screen reader: orca needs speech-dispatcher, whose voices are ~650 MB of
  # the image. To get them back, delete both lines and rebuild.
  # environment.gnome.excludePackages = [ pkgs.orca ];
  # services.speechd.enable = false;
  # SSH, for debugging. Change the password first, or add a key to
  # users.users.nixos.openssh.authorizedKeys.
  # services.openssh.enable = true;
  programs.git.enable = true;
  programs.zsh.enable = true;
  programs.nano.enable = false;
  environment.systemPackages = let 
    niriConfig = pkgs.writeText "niri-config.kdl" (builtins.readFile ./home/niri/config.kdl);
  in with pkgs; [
    vim-full nixos-icons wget fastfetch 
    niri xwayland-satellite waybar fuzzel capitaine-cursors

    (writeShellScriptBin "custom-weaselway-session" ''
      export XDG_CURRENT_DESKTOP=niri
      setpriv --inh-caps=-wake_alarm --ambient-caps=-wake_alarm niri --config ${niriConfig} "$@"
    '')
  ];
  
  users.users.pp = {
    isNormalUser = true;
    shell = pkgs.zsh;

    extraGroups = [
      "users" "wheel" "video" "render" "docker" "libvirtd" "kvm" 
    ];
  };

  fonts = {
    fontconfig = {
      enable = true;

      localConf = ''
        <fontconfig>
          <dir>/mnt/c/Windows/Fonts</dir>
        </fontconfig>
      '';
    };

    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.symbols-only
    ];
  };

  security.sudo.extraConfig = ''
    Defaults env_keep += "http_proxy https_proxy no_proxy"
  '';

  systemd.services.nix-daemon.environment = {
    http_proxy="http://10.158.101.1:8080";
    https_proxy="http://10.158.101.1:8080";
  };

  hardware.graphics.extraPackages = with pkgs; [
    vulkan-loader
  ];
  # The system is a flake; git is needed for its git inputs.
  nix.channel.enable = false;
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Leave this at the release the distro was first installed with.
  system.stateVersion = "26.11";
}
