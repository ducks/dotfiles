{ pkgs, ... }:

{
  imports = [
    ../common/base.nix
    ../common/users.nix
    ../common/desktop.nix
    ../common/packages.nix
    ../common/services.nix
    ../common/uefi.nix
    ../modules/kolide.nix
    ../modules/led-matrix.nix
    ../modules/glow.nix
  ];

  networking.hostName = "framework-work";

  services.gnome.gnome-keyring.enable = true;
  # Keep programs.ssh.startAgent as the only SSH agent.
  services.gnome.gcr-ssh-agent.enable = false;
  security.polkit.enable = true;

  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "ducks" ];
  };

  systemd.user.services.lxqt-policykit-agent = {
    description = "LXQt PolicyKit Agent";
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.lxqt.lxqt-policykit}/bin/lxqt-policykit-agent";
      Restart = "on-failure";
    };
  };

  # 1. Enable the system-wide gpg-agent service (systemd socket).
  # This is all that is needed from the module.
  programs.gnupg.agent.enable = true;

  # 2. Make the necessary tools available to all users.
  # The gpg-agent will find 'pinentry-curses' because it's in the PATH.
  environment.systemPackages = with pkgs; [
    gnupg
    pinentry-curses
    pass
    gns3-gui
    _1password-cli
    llama-cpp
  ];

  hardware.enableRedistributableFirmware = true;

  # Without this the domain resets to world (00) on every disconnect, which
  # disables 6 GHz in the middle of roaming to it.
  boot.extraModprobeConfig = ''
    options cfg80211 ieee80211_regdom=US
  '';

  # Framework 16 LED Matrix spacers
  services.udev.extraRules = ''
    # Framework Laptop 16 - LED Matrix
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="32ac", ATTRS{idProduct}=="0020", MODE="0660", TAG+="uaccess"

    # Keychron K6 HE - grant hidraw access so Keychron Launcher
    # (launcher.keychron.com, uses WebHID) can connect for remapping.
    # GROUP="input" instead of relying on uaccess: the uaccess ACL wasn't
    # actually being applied (confirmed via getfacl showing no ACL entry),
    # so the device stayed root:root 0660 - inaccessible to a non-root user
    # despite the mode bits looking right.
    KERNEL=="hidraw*", ATTRS{idVendor}=="3434", MODE="0660", GROUP="input", TAG+="uaccess"
  '';

  services.gns3-server.enable = true;

  # nix-ld: run unpatched dynamically-linked binaries (e.g. the upstream
  # Claude Code binary) without per-shell wrappers. Installs a stub at
  # /lib64/ld-linux-x86-64.so.2 that redirects to the real Nix linker, so
  # /proc/self/exe and argv[0] stay correct — which the wrapper approach
  # in claude-nixos/shell.nix can't preserve.
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc
    zlib
    openssl
    xz
    sqlite
    curl
  ];
}
