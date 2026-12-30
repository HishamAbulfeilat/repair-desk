#!/bin/sh
# Builds the app for the browser and puts it where the backend serves it.
set -e
cd "$(dirname "$0")/app"
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
rm -rf ../backend/public
cp -r build/web ../backend/public
# Files that this build never loads.
cd ../backend/public/canvaskit
rm -rf skwasm* wimp* webparagraph
find . -name "*.symbols" -delete
