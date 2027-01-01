#!/bin/bash
# zynthian package script for the Open Grand LV2 plugin (zynthian-packages: Plugins/Open Grand).
# Installs the bundle built by the plugin's GitHub CI (x86_64 or arm64): the release VERSION.
# A release is set with tools/package_pr.py (VERSION here, "version" in info.yml).
#
# The work is done by the zynthian-packages library, so this script needs the catalog on the machine
# ($ZYNTHIAN_DIR/zynthian-packages): run it on a zynthian, or with ZYNTHIAN_DIR pointing to a folder that has a
# clone of zynthian-packages (the library is zynthian-packages/zynpackage_lib.sh).

source $ZYNTHIAN_DIR/zynthian-packages/zynpackage_lib.sh

PACKAGE_TYPE="lv2_plugin"
GITHUB="thales77/open-grand-lv2"
# Release tag (vX.Y.Z), or empty: no release yet, install the latest build of the default branch
VERSION="v0.5.0"
SYMBOL="open-grand"
PLUGIN_URI="urn:open-grand-lv2:piano"

# Releases up to v0.4.0 also unpacked their test program next to the bundles. Remove it, only if it is ours
remove_old_check() {
    local file="$ZYNTHIAN_PLUGINS_DIR/lv2/check"
    if [ -f "$file" ] && grep -q "open-grand" "$file"; then
        rm -f "$file"
    fi
}
# The library has no hooks for lv2_plugin packages
do_install() { lv2_plugin_install; remove_old_check; }
do_uninstall() { lv2_plugin_uninstall; remove_old_check; }

zynpackage_main "$@"
