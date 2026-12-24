{ config, pkgs, ... }:

{
  imports = [
    ../modules/interception-caps.nix
    ../modules/nixvim.nix
  ];

  programs = {
    hyprland = {
      enable = true;
    };

    starship.enable = true;
  };

  # Replaces programs.light, which was removed from nixpkgs.
  environment.systemPackages = [ pkgs.brightnessctl ];
  services.actkbd = {
    enable = true;
    bindings = [
      { keys = [ 224 ]; events = [ "key" ]; command = "${pkgs.brightnessctl}/bin/brightnessctl --class=backlight --min-value=1 set 10%-"; }
      { keys = [ 225 ]; events = [ "key" ]; command = "${pkgs.brightnessctl}/bin/brightnessctl --class=backlight set +10%"; }
    ];
  };

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
  };
}
