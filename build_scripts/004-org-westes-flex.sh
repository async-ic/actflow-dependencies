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

# deps: 002 license dir, 004-gettext (autopoint >= 0.23), 004-libtool (>= 2.4.7); host gcc (pre-007) | used by: 006-bison, 072-xyce (find_package FLEX>=2.6)

# builds flex into $ACT_HOME (first on PATH) so cmake's find_package(FLEX) uses it. git checkout ships no configure: ./autogen.sh generates it.

echo
echo "#### flex ####"
echo
cd $EDA_SRC/org-westes-flex
cp COPYING $ACT_HOME/license/LICENSE_org-westes-flex
./autogen.sh || exit 1
# --disable-libfl: the flex binary generates the parsers, its runtime library has no
# consumer
./configure --prefix=$ACT_HOME --disable-libfl || exit 1
make -j$MAKE_JOBS || exit 1
make install || exit 1
