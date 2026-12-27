#!/bin/bash
source "${ZYNTHIAN_DIR:-/zynthian}/zynthian-packages/zynpackage_lib.sh"

PACKAGE_TYPE="lv2_widget"
GITHUB="dmtry3/shiroverb.zyngui"
VERSION="v0.1.0"
BUNDLE="shiroverb.zyngui.lv2"

zynpackage_main "$@"
