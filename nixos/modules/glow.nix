{ ... }:

# Let glow drive the Framework Laptop 16 keyboard's RGB as a Claude status
# lamp. The keyboard exposes a VIA raw-HID interface (usage page 0xFF60), the
# same protocol glow already uses for the Keychron Q0. By default its
# /dev/hidraw* node is root:root, so glow can only open it as root. This rule
# gives the `input` group access (ducks is already in `input`), matching how
# the Q0 enumerates, so `glow` runs unprivileged and can be wired into hooks.
#
# VID:PID 32ac:0012 = "Framework Laptop 16 Keyboard Module - ANSI" (RGB).
#
# Keychron boards need no rule here: they enumerate as root:input 0660 on their
# own. Verified 2026-08-03 with the K6 HE (3434:0e60) - glow drove it
# unprivileged with no udev change.

{
  # Match the hidraw node whose USB parent is the Framework keyboard. Grant the
  # `input` group access and tag it uaccess (so the logged-in user can open it
  # regardless of group). This is the QMK-canonical hidraw rule form.
  services.udev.extraRules = ''
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="32ac", ATTRS{idProduct}=="0012", MODE="0660", GROUP="input", TAG+="uaccess"
  '';
}
