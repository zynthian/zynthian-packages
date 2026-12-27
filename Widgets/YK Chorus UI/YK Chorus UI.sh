#!/bin/bash
source "${ZYNTHIAN_DIR:-/zynthian}/zynthian-packages/zynpackage_lib.sh"

PACKAGE_TYPE="lv2_widget"
GITHUB="dmtry3/yk_chorus.zyngui"
VERSION="v0.1.0"
BUNDLE="yk_chorus.zyngui.lv2"

zynpackage_main "$@"
