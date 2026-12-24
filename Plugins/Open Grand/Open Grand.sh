#!/bin/bash

source $ZYNTHIAN_DIR/zynthian-packages/zynpackage_lib.sh

PACKAGE_TYPE="lv2_plugin"
GITHUB="thales77/open-grand-lv2"
# Release tag (vX.Y.Z), or empty: no release yet, install the latest build of the default branch
VERSION="v0.3.0"
SYMBOL="open-grand"
PLUGIN_URI="urn:open-grand-lv2:piano"

echo "$@" >> /tmp/DEBUG
zynpackage_main "$@"
