<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Ole Richter - Technical University of Denmark
-->

# Pinned versions with update stoppers

Dependencies deliberately held back from their newest upstream release. Do not
bump without resolving the stopper below; most other submodules track the latest
release tag and may be updated freely.

| Dependency | Pinned | Stopper |
|---|---|---|
| trilinos (060) | 16.2.2 | Xyce 7.10 does not build against Trilinos newer than 16.x. Bump only together with Xyce. |
| llvm-project (038) | 14.0.6 | Newest LLVM that builds fluid unmodified. Coupled to fluid, not a general toolchain bump. |
| libxkbcommon (077) | 1.7.0 | Newest that builds with CentOS 7's EPEL meson 0.55; 1.8+ needs meson >= 1.4 (Python >= 3.7). |

# repos without tagged releases

metis / gklib here we stay on the newest commit on the main branch (release branch)