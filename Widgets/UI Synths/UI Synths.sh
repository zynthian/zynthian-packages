#!/bin/bash
# Catalog package, Widgets / UI Synths.
# Requires the zynthian-packages shared library; no per-package installer logic.
source "${ZYNTHIAN_DIR:-/zynthian}/zynthian-packages/zynpackage_lib.sh"
PACKAGE_TYPE="lv2_widget"
GITHUB="dmtry3/zynthian-ui-synths"
VERSION="v0.3.0"
BUNDLE="ui-synths.zyngui.lv2"
zynpackage_main "$@"
