#!/bin/bash
# zynthian package script for the FM1Player LV2 plugin (zynthian-packages: Plugins/FM1Player).
# Installs the bundle built by the plugin's GitHub CI (x86_64 or arm64), with its nine firmware cores: the release
# VERSION, or the latest build when there is no release tag yet. A release is set with tools/package_pr.py
# (VERSION here, "version" in info.yml).
#
# The work is done by the zynthian-packages library, so this script needs the catalog on the machine
# ($ZYNTHIAN_DIR/zynthian-packages): run it on a zynthian, or with ZYNTHIAN_DIR pointing to a folder that has a
# clone of zynthian-packages (the library is zynthian-packages/zynpackage_lib.sh).

source $ZYNTHIAN_DIR/zynthian-packages/zynpackage_lib.sh

PACKAGE_TYPE="lv2_plugin"
GITHUB="ronsum/fm1player-zynthian"
# Release tag (vX.Y.Z), or empty: no release yet, install the latest build of the default branch
VERSION="v0.2.1"
SYMBOL="fm1player"
PLUGIN_URI="urn:fm1player:lv2"

zynpackage_main "$@"
