#!/bin/bash

#
# Copyright 2026 Ole Richter - Technical University of Denmark

#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at http://www.apache.org/licenses/LICENSE-2.0
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

# deps: 002 license dir; host gcc (pre-007) | used by: 004-flex (autopoint in autogen.sh)

# builds gettext into $ACT_HOME (first on PATH): flex 2.7 autogen runs autopoint, which
# needs gettext >= 0.23 (el7 ships 0.19, el9 0.21). Source is the release tarball import,
# configure is shipped. build-only: --disable-shared, so 021 trims all of it.

echo
echo "#### gettext ####"
echo
cd $EDA_SRC/org-debian-gettext
cp COPYING $ACT_HOME/license/LICENSE_org-debian-gettext
# use the shipped generated files (configure, Makefile.in, man pages): git checkout mtimes
# would trigger their regeneration (automake-1.18, help2man). One identical mtime for the
# whole tree: make rebuilds only on a strictly newer prerequisite. -t: GNU + BSD touch.
STAMP=$(date +%Y%m%d%H%M.%S)
find . -type f -exec touch -t "$STAMP" {} +
./configure --prefix=$ACT_HOME --disable-shared --disable-nls --disable-java --disable-csharp \
	--disable-openmp --disable-curses --disable-libasprintf --without-emacs --without-git \
	--without-cvs || exit 1
make -j$MAKE_JOBS || exit 1
make install || exit 1
