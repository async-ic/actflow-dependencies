#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Ole Richter - Technical University of Denmark
#
# Linker test of the Qt libs actflow links. Platform plugins are not checked: they load
# the host's X11/Wayland libs, present only on a desktop.

if [ -d "../tests" ]; then echo "please exec from repository root (one folder up)"; exit 1; fi
echo "#############################"
echo "# qtbase test for linking errors"

source tests/test_helper.sh

lookup_shared_library "libQt6Core${SOEXT}"
lookup_shared_library "libQt6Gui${SOEXT}"
lookup_shared_library "libQt6Widgets${SOEXT}"
