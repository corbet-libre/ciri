# Job-local native shell for ciri (Wayland compositor stack), same shape as
# the reviewed shells. Maps CI DEPS_APT one-to-one; versions come from the
# pinned nixpkgs revision named by .ci/run-cached.sh.
{ pkgs ? import <nixpkgs> { } }:
pkgs.mkShell {
  buildInputs = [
    pkgs.clang
    pkgs.pkg-config
    pkgs.systemd
    pkgs.libgbm
    pkgs.libxkbcommon
    pkgs.mesa
    pkgs.wayland
    pkgs.libinput
    pkgs.dbus
    pkgs.seatd
    pkgs.pipewire
    pkgs.pango
    pkgs.libdisplay-info_0_3
    pkgs.libadwaita
  ];
  LIBCLANG_PATH = "${pkgs.libclang.lib}/lib";
  PKG_CONFIG_PATH = "${pkgs.systemd.dev}/lib/pkgconfig:${pkgs.wayland.dev}/lib/pkgconfig:${pkgs.libinput.dev}/lib/pkgconfig:${pkgs.dbus.lib}/lib/pkgconfig:${pkgs.pipewire.dev}/lib/pkgconfig:${pkgs.pango}/lib/pkgconfig";
}
