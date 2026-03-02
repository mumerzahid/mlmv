#!/bin/sh

set -e # exit if a command fails.

HOMEBREW_NO_AUTO_UPDATE=1 # disable homebrew's automatic updates.

brew tap leoafarias/fvm
brew install fvm

# The default execution directory of this script is the ci_scripts directory.
cd $CI_PRIMARY_REPOSITORY_PATH # change working directory to the root of your cloned repo.

fvm install

# git clone https://github.com/flutter/flutter.git --depth 1 -b stable $HOME/flutter
# export PATH="$PATH:$HOME/flutter/bin"
# 
# Install Flutter artifacts for iOS (--ios), or macOS (--macos) platforms.
fvm flutter precache --ios

# Install Flutter dependencies.
fvm flutter pub get

# Install CocoaPods using Homebrew.
brew install cocoapods

# Install CocoaPods dependencies.
cd ios && pod install # run `pod install` in the `ios` directory.

cd $CI_PRIMARY_REPOSITORY_PATH

fvm flutter pub run build_runner build --delete-conflicting-outputs

fvm flutter build ios --config-only --dart-define-from-file=prod.env --build-name=$(./generate_build_name.sh $CI_BUILD_NUMBER) --build-number=$CI_BUILD_NUMBER

exit 0