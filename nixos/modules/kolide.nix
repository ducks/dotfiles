{ config, pkgs, ... }:

let
  nix-agent-flake = builtins.fetchTarball {
    url = "https://github.com/kolide/nix-agent/archive/faddc6b4250ddf6cdc341b999b7b9b162f874c89.tar.gz";
    sha256 = "19rcf950kq0slvr2jd7afvzpd9xhlw2glh2yypwzzglwf2hkah9f";
  };
in
{
  imports = [
    "${nix-agent-flake}/modules/kolide-launcher"
  ];

  # Note: Use k2device.kolide.com, NOT app.kolide.com
  # The launcher only recognizes k2device.kolide.com for enabling the control
  # service and desktop runner (needed for browser-based enrollment)
  services.kolide-launcher = {
    enable = true;
    kolideHostname = "k2device.kolide.com";
    updateChannel = "nightly";
  };
}
