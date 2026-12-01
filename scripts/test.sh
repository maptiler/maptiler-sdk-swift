#!/bin/bash
#
# Runs the MapTilerSDK unit tests on an iOS simulator.
# Single source of truth for the test command used locally, in CI and by agents.
#
# Usage: ./scripts/test.sh [simulator name]   (default: iPhone 16)
#
# Uses the SwiftPM-generated "MapTilerSDK-Package" scheme, which includes every
# target and test target. Per-product schemes (MapTilerSDK, MapTilerSDKLocation)
# have no test action.

set -euo pipefail

SCHEME="MapTilerSDK-Package"
DEVICE="${1:-iPhone 16}"

cd "$(dirname "$0")/.."

xcrun xcodebuild test \
  -sdk iphonesimulator \
  -scheme "$SCHEME" \
  -destination "platform=iOS Simulator,name=$DEVICE" \
  -retry-tests-on-failure -test-iterations 3
