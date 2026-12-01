#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Ole Richter - Technical University of Denmark
#
# deps: 006-bison, meson+ninja (build system) | used by: 090-qtbase (QtGui, xcb + wayland plugins)
#
# Builds libxkbcommon + libxkbcommon-x11 (linux only). Bundled: Qt 6 needs xkbcommon >= 0.9,
# el7 ships 0.7.1, ubuntu 16.04 0.5.0. Keymap/locale data stays the host's (X11 paths below).
# Pinned 1.7.0: newest that builds with el7's EPEL meson 0.55 (1.8+ needs meson >= 1.4).

if [ "$(uname -s)" = "Darwin" ]; then
	echo "skip libxkbcommon: linux only"
	exit 0
fi

echo "#############################"
echo "# libxkbcommon"
cd $EDA_SRC/org-xkbcommon-libxkbcommon || exit 1
cp LICENSE $ACT_HOME/license/LICENSE_org-xkbcommon-libxkbcommon

meson setup build --prefix=$ACT_HOME --libdir=lib --buildtype=release \
	-Dxkb-config-root=/usr/share/X11/xkb -Dxkb-config-extra-path=/etc/xkb \
	-Dx-locale-root=/usr/share/X11/locale \
	-Denable-x11=true -Denable-wayland=false -Denable-xkbregistry=false \
	-Denable-tools=false -Denable-docs=false -Denable-bash-completion=false || exit 1
ninja -C build -j$MAKE_JOBS || exit 1
ninja -C build install || exit 1
