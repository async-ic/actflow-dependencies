#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Ole Richter - Technical University of Denmark
#
# deps: 090-qtbase | used by: testing act_viewer (Qt6::Core5Compat)
#
# Qt module build against the installed qtbase: inherits its prefix and lib/qt6 layout.

echo "#############################"
echo "# qt5compat"
cd $EDA_SRC/io-qt-qt5compat || exit 1
# + codec copyright lines (qt_attribution.json)
{ find LICENSES -name '*.txt' ! -name 'LicenseRef-Qt-Commercial.txt' | sort | xargs cat
  find . -name qt_attribution.json ! -path './tests/*' ! -path './examples/*' | sort | xargs cat
} > $ACT_HOME/license/LICENSE_io-qt-qt5compat

mkdir -p build && cd build || exit 1
cmake -D CMAKE_PREFIX_PATH=$ACT_HOME -D QT_BUILD_EXAMPLES=OFF -D QT_BUILD_TESTS=OFF \
-G "Unix Makefiles" .. || exit 1
make -j$MAKE_JOBS || exit 1
make install || exit 1
