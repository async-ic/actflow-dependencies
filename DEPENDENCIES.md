<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Ole Richter - Technical University of Denmark
-->

# Build dependency overview

Two stacked builds install into a shared `$ACT_HOME` (may be incomplete):

1. **act-actflow-dependencies** (this repo) — toolchain + libs + Xyce, via
   `build_scripts/0NN-*.sh` in numeric order.
2. **yale-asyncvlsi-actflow** (upstream, unmodified) — ACT flow tools into the same
   `$ACT_HOME`, ordered by its top-level `build`.

The `# deps: … | used by: …` header in each `build_scripts/*.sh` is authoritative;
this is the summary.

## 1. act-actflow-dependencies

Toolchain (to `$ACT_HOME/bin`, on PATH; 002/003/004/006 build-only):
- 002 autoconf → 003, 006 · 003 automake → 006, 030, 044
- 004 flex → 006, 072 · 005 cmake → all cmake builds · 006 bison → 072
- 007 gcc16 → everything after

Libraries (built with gcc16):
- 010 ncurses → 012 · 010 zlib → 042
- 030 mpich → 042, 057, 060, 072
- 050 fftw → 060, 072 · 052 eigen → 060 · 054 openblas → 060 (BLAS/LAPACK) · 056 AMD → 060
- 057 metis → 060 (ShyLU-Basker)
- 060 trilinos → 072 · 072 xyce → actsim
- 044 numactl → actflow Galois/BiPart/PWRoute/SPRoute (libnuma)
- 076 freetype + 077 xkbcommon (linux) → 090 · 090 qtbase (Core/Gui/Widgets) → actflow Dali GUI
- testing (1xx): 110 qtsvg, 111 qt5compat → act_viewer
- runtime/downstream only: 012 libedit, 042 boost

GUI: qtbase links the host fontconfig (any desktop install carries it); its xcb/wayland
platform plugins load the host X11/Wayland libs. None of these are shipped. freetype and
xkbcommon are bundled: el7's are too old for Qt 6.12.

Notes: 048 superlu + 058 superlu_dist disabled (unused; Xyce comments them out). 057
metis+gklib feed trilinos ShyLU-Basker (METIS_LIBRARY_NAMES="metis;GKlib"); its parmetis
is disabled (no ParMETIS TPL, absent from the xyce.in link line actsim uses), see 057 and
.gitmodules. 060 matches Xyce's recommended config (MueLu off, COMPLEX_DOUBLE). boost is
downstream-only (interact). 020 readline, 022 libffi/tcl and 046 fmt are disabled: nothing
links or detects them - act's interactive tools use libedit, tcl's consumers (magic/irsim/tk)
are disabled. Trilinos exports no MPI lib, so 060/072 build with `mpicc/mpicxx/mpif90`.

## 2. yale-asyncvlsi-actflow (order from `./build`)

act → Galois → lefdef → annotate → phyDB → layout → BiPart(lefdef,Galois) →
Dali(phyDB,lefdef) → PWRoute/SPRoute/TritonRoute(phyDB,lefdef) → stdlib →
expropt → chp2prs(expropt) → interact → dflowmap →
fpga_proto/xcell/dflow2dot/sky130l/utils → actsim(xyce)

`act` is the base for every tool; Galois is built here, not in the deps package.

## 3. Bridge (deps package → flow)

gcc16 + cmake → all · xyce → actsim · libedit → actsim/interact/prsim ·
boost → interact (filesystem, iostreams, log, log_setup, serialization, thread) ·
qtbase → Dali (optional GUI, auto-detected) · qtbase+qtsvg+qt5compat → act_viewer ·
mpich/metis/amd/fftw/openblas → trilinos + xyce (static, via `include/xyce.in`)
