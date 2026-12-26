#!/bin/bash
source "${ZYNTHIAN_DIR:-/zynthian}/zynthian-packages/zynpackage_lib.sh"

PACKAGE_TYPE="lv2_widget"
GITHUB="dmtry3/vaporizer2.zyngui"
VERSION="v0.1.0"
BUNDLE="vaporizer2.zyngui.lv2"

zynpackage_main "$@"
