#!/bin/bash

#
# Copyright 2026, 2022 Ole Richter - Technical University of Denmark, University of Groningen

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

# deps: host gcc | used by: all cmake builds (052,056,057,060,072)

echo "#############################"
echo "#build cmake"
cd $EDA_SRC/org-kitware-cmake
# bundled libs (cmcurl, ...) install their own notices into doc/cmake-*/
cp LICENSE.rst $ACT_HOME/license/LICENSE_org-kitware-cmake
./bootstrap --prefix=/$ACT_HOME -- -DCMAKE_USE_OPENSSL=OFF  || exit 1
make || exit 1
make install || exit 1
