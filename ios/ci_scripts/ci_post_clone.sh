#!/bin/sh

set -e # exit if a command fails.

HOMEBREW_NO_AUTO_UPDATE=1 # disable homebrew's automatic updates.

# Install Flutter artifacts for iOS (--ios), or macOS (--macos) platforms.
flutter precache --ios

# Install Flutter dependencies.
flutter pub get

# Install CocoaPods using Homebrew.
brew install cocoapods

# Install CocoaPods dependencies.
cd ios && pod install # run `pod install` in the `ios` directory.

cd $CI_PRIMARY_REPOSITORY_PATH

flutter pub run build_runner build --delete-conflicting-outputs

flutter build ios --config-only --dart-define-from-file=prod.env --build-name=$(./generate_build_name.sh $CI_BUILD_NUMBER) --build-number=$CI_BUILD_NUMBER

exit 0