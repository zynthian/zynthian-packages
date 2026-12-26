#!/bin/bash
source "${ZYNTHIAN_DIR:-/zynthian}/zynthian-packages/zynpackage_lib.sh"

PACKAGE_TYPE="lv2_widget"
GITHUB="dmtry3/argotlunar2.zyngui"
VERSION="v0.1.0"
BUNDLE="argotlunar2.zyngui.lv2"

zynpackage_main "$@"
