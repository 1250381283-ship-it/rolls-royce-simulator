#!/bin/bash
# Builds an UNSIGNED .ipa on a Mac, for signing afterwards with your
# own Apple account (AltStore / SideStore). An unsigned IPA cannot be
# installed directly — see README.md.
#
# Usage:  ./build-unsigned-ipa.sh
# Output: RollsRoyceSimulator-unsigned.ipa next to this script.
set -euo pipefail
cd "$(dirname "$0")"

xcodebuild \
  -project RollsRoyceSimulator.xcodeproj \
  -scheme RollsRoyceSimulator \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  build

rm -rf Payload RollsRoyceSimulator-unsigned.ipa
mkdir -p Payload
cp -R build/Build/Products/Release-iphoneos/RollsRoyceSimulator.app Payload/
zip -r RollsRoyceSimulator-unsigned.ipa Payload
rm -rf Payload

echo ""
echo "Done: $(pwd)/RollsRoyceSimulator-unsigned.ipa"
echo "This IPA is unsigned. Sign it with AltStore/SideStore using your"
echo "own Apple account before installing (see README.md)."
