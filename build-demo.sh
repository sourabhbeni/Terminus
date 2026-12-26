#!/bin/bash
# Build the Demo app (demo/Demo.xcodeproj) as an unsigned IPA.
# This is the SpringBoard RemoteCall demo with the logo overlay;
# build.sh builds the separate Terminus KRW proof app.
set -e

cd "$(dirname "$0")"

WORKING_LOCATION="$(pwd)"

mkdir -p build

# No shared scheme in Demo.xcodeproj, so build the Demo target directly.
xcodebuild -project "$WORKING_LOCATION/demo/Demo.xcodeproj" \
    -target Demo \
    -configuration Release \
    -sdk iphoneos \
    SYMROOT="$WORKING_LOCATION/build/DemoProducts" \
    OBJROOT="$WORKING_LOCATION/build/DemoIntermediates" \
    clean build \
    CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO CODE_SIGN_ENTITLEMENTS="" CODE_SIGNING_ALLOWED="NO"

DD_APP_PATH="$WORKING_LOCATION/build/DemoProducts/Release-iphoneos/Demo.app"
TARGET_APP="$WORKING_LOCATION/build/Demo.app"
rm -rf "$TARGET_APP"
cp -r "$DD_APP_PATH" "$TARGET_APP"

codesign --remove "$TARGET_APP" || true
rm -rf "$TARGET_APP/_CodeSignature" "$TARGET_APP/embedded.mobileprovision"

cd build
rm -rf Payload Demo.ipa
mkdir Payload
cp -r Demo.app Payload/Demo.app
strip Payload/Demo.app/Demo || true
zip -vr Demo.ipa Payload
rm -rf Demo.app Payload
