SHELL := /bin/bash

DESTINATION ?= platform=iOS Simulator,name=iPhone 18 Pro
DERIVED ?= .build-ios
BUNDLE_ID ?= com.lumaclock.app
APP := $(DERIVED)/Build/Products/Debug-iphonesimulator/LumaClock.app
ICON := LumaClock/Assets.xcassets/AppIcon.appiconset/AppIcon.png
VERSION ?=
BUILD ?=
PREFIX ?=

.PHONY: icon project build test test-kit run ipa clean

## Regenerate the 1024 pt app icon from the shared brand mark geometry.
icon:
	cd LumaClockKit && swift run --disable-sandbox lumaclock-icongen "$(CURDIR)/$(ICON)"

## Regenerate LumaClock.xcodeproj/project.pbxproj after adding or removing sources.
project:
	python3 scripts/generate_xcodeproj.py

## Build the app, widget extension and test bundle for the simulator (run `make project` after changing sources).
build:
	xcodebuild -project LumaClock.xcodeproj -scheme LumaClock \
		-destination '$(DESTINATION)' -derivedDataPath $(DERIVED) build

## Run the unit tests inside the iOS Simulator (run `make project` after changing sources).
test:
	xcodebuild -project LumaClock.xcodeproj -scheme LumaClock \
		-destination '$(DESTINATION)' -derivedDataPath $(DERIVED) test

## Run the portable package tests on the Mac host (fast feedback loop).
test-kit:
	cd LumaClockKit && swift test --disable-sandbox

## Install and launch on an already-booted simulator.
run: build
	xcrun simctl install booted "$(APP)"
	xcrun simctl launch booted $(BUNDLE_ID)

## Build an unsigned release IPA (+ dSYMs) into dist/. Optional: VERSION=1.2.3 BUILD=7 PREFIX=LumaClock-nightly
ipa:
	MARKETING_VERSION="$(VERSION)" BUILD_NUMBER="$(BUILD)" PREFIX="$(PREFIX)" bash scripts/package_ipa.sh

clean:
	rm -rf $(DERIVED) LumaClockKit/.build LumaClockKit/.swiftpm
