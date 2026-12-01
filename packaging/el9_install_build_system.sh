#!/bin/bash

# Build system for the ABI 5.14 variants (x86-64-v3/v4 on AlmaLinux 9, armv8.5-a on Rocky 9).

# tart VMs run the job as an unprivileged user with passwordless sudo, containers as root
SUDO=""
[ "$(id -u)" -ne 0 ] && SUDO="sudo"

$SUDO dnf install -y 'dnf-command(config-manager)' git wget
$SUDO dnf config-manager --set-enabled crb
$SUDO dnf install -y epel-release
echo "repo setup"
# gmp/mpfr/mpc/zlib devel: needed to configure/build the gcc bootstrap in 007-org-gnu-gcc.sh
# patchelf: the portable-install pass (packaging/relocate.sh) sets every rpath with it
# glibc-gconv-extra: all iconv charsets; without, 004-gettext's iconv check fails and its
# msgfmt cannot convert non-UTF-8 po files (flex da.po)
$SUDO dnf install -y gcc gcc-c++ gcc-gfortran m4 autoconf automake bison flex gperf libtool python3 tcsh patch texinfo help2man gettext-devel po4a which gmp-devel mpfr-devel libmpc-devel zlib-devel patchelf gzip gnupg2 glibc-gconv-extra
# qtbase X11/wayland platform plugins + fontconfig: host libs, headers only (not shipped); meson/ninja: libxkbcommon
$SUDO dnf install -y meson ninja-build libxcb-devel xcb-util-devel xcb-util-image-devel xcb-util-keysyms-devel xcb-util-renderutil-devel xcb-util-wm-devel xcb-util-cursor-devel wayland-devel fontconfig-devel
echo "install done"
