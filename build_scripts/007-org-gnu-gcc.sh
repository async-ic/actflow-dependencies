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

# deps: host gcc/devtoolset | used by: every package built after (008+) compiles with this gcc16

# builds a fully self-hosted gcc 16 (c,c++,fortran) into $ACT_HOME. $ACT_HOME/bin
# is first on PATH, so every later build_scripts/*.sh compiles with gcc 16 instead
# of the host/devtoolset compiler; the shipped package carries a complete, matching
# compiler + runtime (libstdc++/libgcc_s/libgfortran/libgomp, plus libquadmath on
# x86 - gcc has no __float128 on aarch64, so none is built there).

source packaging/relocate.sh

# gcc has no aarch64-*-darwin* target: gcc/config.gcc lists only i386/x86_64/powerpc
# darwin, so gcc/configure aborts with "Configuration aarch64-apple-darwin not supported".
# macOS builds with the system clang instead; 008-org-llvm-openmp.sh supplies the OpenMP
# runtime that libgomp provides here, and Accelerate the BLAS/LAPACK that needs Fortran.
if [ "$(uname -s)" = "Darwin" ]; then
	echo "skip gcc: no aarch64-darwin target upstream, macOS builds with the system clang"
	exit 0
fi

echo
echo "#### build a fully bootstrapped gcc 16, installed into ACT_HOME ####"
echo

cd $EDA_SRC/org-gnu-gcc/
cp COPYING.LIB $ACT_HOME/license/LICENSE_org-gnu-gcc-lib
cat COPYING3.LIB >> $ACT_HOME/license/LICENSE_org-gnu-gcc-lib
# compiler: GPLv3, runtime libs (libstdc++, libgcc_s, libgfortran, libgomp): GPLv3 + runtime exception
cat COPYING3 COPYING.RUNTIME > $ACT_HOME/license/LICENSE_org-gnu-gcc

# stage 1: throwaway gcc 16 (c,c++) built by the host compiler, single-pass -
# only exists to host stage 2, GCC's own sources only need a C++11 host.
echo
echo "#### stage 1: throwaway gcc 16 (c,c++), built by the host compiler ####"
echo

BOOTSTRAP_ROOT=$EDA_SRC/../gcc-bootstrap
rm -rf $BOOTSTRAP_ROOT
mkdir -p $BOOTSTRAP_ROOT/stage1-build

cd $BOOTSTRAP_ROOT/stage1-build
$EDA_SRC/org-gnu-gcc/configure --prefix=$BOOTSTRAP_ROOT/stage1 \
	--enable-languages=c,c++ --disable-multilib --disable-bootstrap --with-pic || exit 1
make -j$MAKE_JOBS || exit 1
make install || exit 1

# stage 2: gcc 16 (c,c++,fortran), 3-stage self-comparing bootstrap, installed
# into $ACT_HOME. Sanitizers/libitm/nls are dropped (unused here); install-strip
# drops debug symbols - both cut install size (cc1plus: ~410MB -> ~46MB).
echo
echo "#### stage 2: gcc 16 (c,c++,fortran), properly bootstrapped, installed into ACT_HOME ####"
echo

mkdir -p $BOOTSTRAP_ROOT/stage2-build
cd $BOOTSTRAP_ROOT/stage2-build
# PATH/CC/CXX must be exported, not just prefixed on configure: configure
# records them as bare words, so make re-resolves "gcc"/"g++" via PATH later -
# a prefix on the configure line alone would fall back to the host compiler.
export PATH=$BOOTSTRAP_ROOT/stage1/bin:$PATH
export CC=gcc CXX=g++
# CFLAGS/LDFLAGS on configure cover gcc's own host tools; target runtime libs
# (libstdc++/libgfortran/...) are governed by *_FOR_TARGET instead.
# no build-time rpath: gcc's recursive make mangles a literal '$ORIGIN', and patchelf
# adds the real rpath post-install below (it can add one to binaries that have none).
# --with-build-config=no: the default 'bootstrap-debug' appends -gtoggle to stage 2,
# which would switch debug info back ON for the flags set on make below. Only the
# debug-vs-nodebug codegen check is dropped, the stage2/stage3 object compare stays.
$EDA_SRC/org-gnu-gcc/configure --prefix=$ACT_HOME --libdir=$ACT_HOME/lib \
	--enable-languages=c,c++,fortran --disable-multilib --disable-libsanitizer --disable-libitm --disable-nls --with-pic \
	--with-build-config=no \
	CFLAGS_FOR_TARGET="-I$ACT_HOME/include ${CFLAGS}" \
	CXXFLAGS_FOR_TARGET="-I$ACT_HOME/include ${CXXFLAGS}" \
	LDFLAGS_FOR_TARGET="-L$ACT_HOME/lib ${LDFLAGS}" || exit 1
# STAGE1_CFLAGS/BOOT_CFLAGS: the bootstrap stages ignore CFLAGS and default to
# '-g' / '-g -O2'. install-strip discards that debug info, linking it is what
# OOM-killed ld on the arm VM.
make -j$MAKE_JOBS STAGE1_CFLAGS='-O2' BOOT_CFLAGS='-O2' || exit 1
make install-strip || exit 1

# symlink cc->gcc: gcc ships no 'cc', else cmake probes the host cc (gcc 11) and
# mixes toolchains -> LTO archive mismatch (metis <-> parmetis).
ln -sf gcc $ACT_HOME/bin/cc

rm -rf $BOOTSTRAP_ROOT

# linux64 targets (x86_64, aarch64) hardcode runtime libs into lib64/ regardless of --libdir (that
# only covers gcc's own host-side bits) - consolidate into lib/ to match the
# rest of the project's convention (rpath, -L flags, ...).
if [ -d $ACT_HOME/lib64 ]; then
	mv $ACT_HOME/lib64/* $ACT_HOME/lib/
	rmdir $ACT_HOME/lib64
	# repoint moved .la files off the old lib64 path (else libtool links against
	# libgfortran/libquadmath break).
	sed_i 's|/lib/\.\./lib64|/lib|g' $ACT_HOME/lib/*.la
fi

# portable-install pass. Must run here (not only the final build-wide one): gcc is the
# compiler for 010-072, so it needs its runtime libs resolvable before those run.
relocate_tree "$ACT_HOME"

# libbacktrace isn't installed by gcc's own "make install" (an internal helper
# lib, not a public target library) - build it standalone, using the gcc we
# just installed.
echo
echo "#### build libbacktrace ####"
echo

cd $EDA_SRC/org-gnu-gcc/libbacktrace
./configure --prefix=$ACT_HOME --with-pic --disable-multilib CPPFLAGS="-I$ACT_HOME/include ${CPPFLAGS}" LDFLAGS="-L$ACT_HOME/lib ${LDFLAGS}" || exit 1
make || exit 1
make install || exit 1
