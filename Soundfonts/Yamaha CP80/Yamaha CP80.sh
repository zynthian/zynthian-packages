#!/bin/bash
# Package script of Yamaha CP80: the CP80 folder of the GitHub repository sfzinstruments/GregSullivan.E-Pianos, installed in the sfz soundfonts.
# It uses the zynthian-packages library, so it needs the catalog at $ZYNTHIAN_DIR/zynthian-packages.

source $ZYNTHIAN_DIR/zynthian-packages/zynpackage_lib.sh

PACKAGE_TYPE="github_clone"
GITHUB="sfzinstruments/GregSullivan.E-Pianos"
SUBDIR="CP80"
DST_DIR="$ZYNTHIAN_DATA_DIR/soundfonts/sfz/Pianos"
DIRNAME="Yamaha CP80"

zynpackage_main "$@"
