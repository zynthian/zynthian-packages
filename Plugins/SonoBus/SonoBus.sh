#!/bin/bash
# zynthian package script for the SonoBus LV2 plugin (zynthian-packages: Plugins/SonoBus).
# Installs the bundle built by the plugin's GitHub CI (x86_64 or arm64): the release VERSION, or the latest build
# when there is no release tag yet. A release is set with tools/package_pr.py (VERSION here, "version" in info.yml).
#
# The work is done by the zynthian-packages library, so this script needs the catalog on the machine
# ($ZYNTHIAN_DIR/zynthian-packages): run it on a zynthian, or with ZYNTHIAN_DIR pointing to a folder that has a
# clone of zynthian-packages (the library is zynthian-packages/zynpackage_lib.sh).

source $ZYNTHIAN_DIR/zynthian-packages/zynpackage_lib.sh

PACKAGE_TYPE="lv2_plugin"
GITHUB="dmtry3/zynthian-sonobus"
# Release tag (vX.Y.Z), or empty: no release yet, install the latest build of the default branch
VERSION="v1.7.2"
SYMBOL="SonoBus"
PLUGIN_URI="https://sonobus.net/lv2/sonobus"

zynpackage_main "$@"
