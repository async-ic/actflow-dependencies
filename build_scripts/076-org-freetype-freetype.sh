#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Ole Richter - Technical University of Denmark
#
# deps: 005-cmake, 010-zlib | used by: 090-qtbase (QtGui font rendering)
#
# Builds libfreetype (linux only, macos renders with CoreText). Bundled: Qt 6.11+ needs
# freetype >= 2.9 (FT_Done_MM_Var), el7 ships 2.8. Same soname as the host's, so the host
# fontconfig loads this one too: one freetype per process.

if [ "$(uname -s)" = "Darwin" ]; then
	echo "skip freetype: linux only"
	exit 0
fi

echo "#############################"
echo "# freetype"
cd $EDA_SRC/org-freetype-freetype || exit 1
cat LICENSE.TXT docs/FTL.TXT docs/GPLv2.TXT > $ACT_HOME/license/LICENSE_org-freetype-freetype

cmake -B build \
-D CMAKE_INSTALL_PREFIX=$ACT_HOME \
-D CMAKE_PREFIX_PATH=$ACT_HOME \
-D CMAKE_INSTALL_LIBDIR=lib \
-D CMAKE_BUILD_TYPE=Release \
-D BUILD_SHARED_LIBS=ON \
-D FT_REQUIRE_ZLIB=ON \
-D FT_DISABLE_BZIP2=ON -D FT_DISABLE_PNG=ON -D FT_DISABLE_HARFBUZZ=ON -D FT_DISABLE_BROTLI=ON \
. || exit 1
cmake --build build -j$MAKE_JOBS || exit 1
cmake --install build || exit 1
