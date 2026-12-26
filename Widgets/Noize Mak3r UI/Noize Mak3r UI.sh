#!/bin/bash
source "${ZYNTHIAN_DIR:-/zynthian}/zynthian-packages/zynpackage_lib.sh"

PACKAGE_TYPE="lv2_widget"
GITHUB="dmtry3/noize_mak3r.zyngui"
VERSION="v0.1.0"
BUNDLE="noize_mak3r.zyngui.lv2"

zynpackage_main "$@"
