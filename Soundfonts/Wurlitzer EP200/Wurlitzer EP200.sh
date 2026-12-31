#!/bin/bash
# Package script of Wurlitzer EP200: the Wurlitzer EP200 folder of the GitHub repository sfzinstruments/GregSullivan.E-Pianos, installed in the sfz soundfonts.
# It uses the zynthian-packages library, so it needs the catalog at $ZYNTHIAN_DIR/zynthian-packages.

source $ZYNTHIAN_DIR/zynthian-packages/zynpackage_lib.sh

PACKAGE_TYPE="github_clone"
GITHUB="sfzinstruments/GregSullivan.E-Pianos"
SUBDIR="Wurlitzer EP200"
DST_DIR="$ZYNTHIAN_DATA_DIR/soundfonts/sfz/Pianos"
DIRNAME="Wurlitzer EP200"

zynpackage_main "$@"
