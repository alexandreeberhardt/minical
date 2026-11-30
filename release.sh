#!/bin/zsh
# Builds a universal (Apple silicon + Intel) MiniCal.app and zips it for a GitHub release.
set -e
cd "$(dirname "$0")"
./build.sh
swift build -c release --triple arm64-apple-macosx14.0
swift build -c release --triple x86_64-apple-macosx14.0
lipo -create -output build/MiniCal.app/Contents/MacOS/MiniCal \
    .build/arm64-apple-macosx/release/MiniCal \
    .build/x86_64-apple-macosx/release/MiniCal
codesign --force --sign - build/MiniCal.app
rm -f build/MiniCal.zip
ditto -c -k --keepParent build/MiniCal.app build/MiniCal.zip
echo "OK: build/MiniCal.zip"
