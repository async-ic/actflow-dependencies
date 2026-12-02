#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Ole Richter - Technical University of Denmark
#
# deps: 005-cmake, 010-zlib, 076-freetype, 077-libxkbcommon | used by: actflow Dali (optional GUI), testing act_viewer
#
# Builds a minimal qtbase: Core, Gui, Widgets; no OpenGL/Vulkan, dbus, network, sql, ...
# - linux: xcb (X11) + wayland platform plugins. Their libxcb*/libwayland* stay the host's
#   (not shipped), loaded only when a window opens; headless use needs neither.
#   fontconfig is a host lib.
#   harfbuzz/png/pcre2/libb2/... are Qt's bundled copies, so QtCore/Gui pull no other host lib.
# - macos: cocoa plugin, plain dylibs (no frameworks) for relocate_tree.
# - Qt-only files go below lib/qt6 (tools, plugins, mkspecs) and include/qt6; libs and
#   lib/cmake stay in $ACT_HOME/lib, where the relative rpath points. Qt finds its plugins
#   relative to libQt6Core.

echo "#############################"
echo "# qtbase"
# -P: physical path, qtbase refuses a build dir below a symlink (macOS /var/tmp -> /private/var/tmp)
cd -P $EDA_SRC/io-qt-qtbase || exit 1
# license texts by SPDX id (no commercial text: used under LGPL-3.0) + the bundled
# components' copyright lines from their qt_attribution.json
{ find LICENSES -name '*.txt' ! -name 'LicenseRef-Qt-Commercial.txt' | sort | xargs cat
  find . -name qt_attribution.json ! -path './tests/*' ! -path './examples/*' | sort | xargs cat
} > $ACT_HOME/license/LICENSE_io-qt-qtbase

if [ "$(uname -s)" = "Darwin" ]; then
	QT_PLATFORM_FLAGS="-D FEATURE_framework=OFF"
else
	# explicit ON: fail at configure instead of silently dropping a platform
	QT_PLATFORM_FLAGS="-D FEATURE_xcb=ON -D FEATURE_wayland=ON -D FEATURE_xkbcommon=ON \
	-D FEATURE_fontconfig=ON -D FEATURE_system_freetype=ON \
	-D FEATURE_xcb_xlib=OFF -D FEATURE_xcb_sm=OFF -D FEATURE_system_xcb_xinput=OFF \
	-D FEATURE_libudev=OFF -D FEATURE_libinput=OFF -D FEATURE_mtdev=OFF -D FEATURE_tslib=OFF \
	-D FEATURE_eglfs=OFF -D FEATURE_linuxfb=OFF -D FEATURE_journald=OFF -D FEATURE_glib=OFF \
	-D FEATURE_icu=OFF -D FEATURE_gtk3=OFF"
fi

# build-time tools (syncqt, moc, ...) run from the build tree: need the bundle's libstdc++
export LD_LIBRARY_PATH=$ACT_HOME/lib

mkdir -p build && cd build || exit 1
cmake \
-D CMAKE_INSTALL_PREFIX=$ACT_HOME \
-D CMAKE_PREFIX_PATH=$ACT_HOME \
-D CMAKE_BUILD_TYPE=Release \
-D BUILD_SHARED_LIBS=ON \
-D QT_BUILD_EXAMPLES=OFF \
-D QT_BUILD_TESTS=OFF \
-D INSTALL_BINDIR=lib/qt6/bin \
-D INSTALL_ARCHDATADIR=lib/qt6 \
-D INSTALL_MKSPECSDIR=lib/qt6/mkspecs \
-D INSTALL_DATADIR=share/qt6 \
-D INSTALL_INCLUDEDIR=include/qt6 \
-D INPUT_opengl=no -D FEATURE_vulkan=OFF -D FEATURE_dbus=OFF \
-D FEATURE_sql=OFF -D FEATURE_network=OFF -D FEATURE_printsupport=OFF \
-D FEATURE_concurrent=OFF -D FEATURE_testlib=OFF -D FEATURE_xml=OFF -D FEATURE_zstd=OFF \
-D FEATURE_jpeg=OFF -D FEATURE_system_zlib=ON \
-D FEATURE_system_harfbuzz=OFF -D FEATURE_system_pcre2=OFF -D FEATURE_system_png=OFF \
-D FEATURE_system_doubleconversion=OFF -D FEATURE_system_libb2=OFF \
-D FEATURE_system_textmarkdownreader=OFF \
$QT_PLATFORM_FLAGS \
-G "Unix Makefiles" \
.. || exit 1
make -j$MAKE_JOBS || exit 1
make install || exit 1
