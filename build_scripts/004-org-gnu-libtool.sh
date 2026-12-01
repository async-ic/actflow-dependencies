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

# deps: 002-autoconf, 003-automake; host gcc (pre-007), help2man, makeinfo, xz | used by: 004-flex (LT_PREREQ 2.4.7), 030-mpich, 044-numactl (autoreconf)

# builds libtool into $ACT_HOME (first on PATH): flex 2.7 needs libtool >= 2.4.7. git checkout ships no configure: bootstrap generates it from
# the gnulib submodule. build-only: libltdl not installed.

echo
echo "#### libtool ####"
echo
cd $EDA_SRC/org-gnu-libtool
# packed --exclude-vcs: no .git; freeze the version from NEWS for git-version-gen.
sed -n 's/^\* Noteworthy changes in release \([0-9][0-9.]*\).*/\1/p' NEWS | head -1 > .tarball-version
# ltversion.m4 serial: upstream's git commit count (< 5000), unavailable without .git; 
# placeholder from the version instead (2.6.2 -> 20602).
awk -F. '{print $1*10000 + $2*100 + $3}' .tarball-version > .serial
./bootstrap --skip-git --skip-po --gnulib-srcdir="$EDA_SRC/org-gnu-libtool/gnulib" || exit 1
# COPYING is installed by bootstrap (gnulib doc/COPYINGv2)
cp COPYING $ACT_HOME/license/LICENSE_org-gnu-libtool
# macOS: g-prefixed (glibtool/glibtoolize, as brew), else it shadows Apple's /usr/bin/libtool
# archiver (libtool -static). consumers find it via LIBTOOLIZE=glibtoolize (macos env).
LT_PREFIX=""
[ "$(uname -s)" = "Darwin" ] && LT_PREFIX="--program-prefix=g"
./configure --prefix=$ACT_HOME --disable-ltdl-install $LT_PREFIX || exit 1
make -j$MAKE_JOBS || exit 1
make install || exit 1
