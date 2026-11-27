#!/usr/bin/env bash
# install/deps/kitty.sh
#
# Linux terminal for the linux-desktop profile; macOS uses Ghostty instead.

dep_name()      { echo "kitty"; }
dep_platforms() { echo "linux"; }
dep_is_installed() { is_installed kitty; }
dep_install() {
  apt_install kitty
}
