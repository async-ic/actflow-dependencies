#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Ole Richter - Technical University of Denmark
#
# deps: 090-qtbase | used by: testing act_viewer (Qt6::Svg)
#
# Qt module build against the installed qtbase: inherits its prefix and lib/qt6 layout.

echo "#############################"
echo "# qtsvg"
cd $EDA_SRC/io-qt-qtsvg || exit 1
find LICENSES -name '*.txt' ! -name 'LicenseRef-Qt-Commercial.txt' | sort | xargs cat > $ACT_HOME/license/LICENSE_io-qt-qtsvg

mkdir -p build && cd build || exit 1
cmake -D CMAKE_PREFIX_PATH=$ACT_HOME -D QT_BUILD_EXAMPLES=OFF -D QT_BUILD_TESTS=OFF \
-G "Unix Makefiles" .. || exit 1
make -j$MAKE_JOBS || exit 1
make install || exit 1
