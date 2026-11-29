SHELL := /bin/bash
.PHONY: ipa clean

IPA_OUT ?= $(CURDIR)/GeminiNative-RealDevice.ipa
APP_NAME ?= GeminiNative
WORK_DIR ?= /tmp/GeminiNativeV5Build

ipa:
	rm -rf "$(WORK_DIR)" "$(IPA_OUT)"
	mkdir -p "$(WORK_DIR)/Payload/$(APP_NAME).app"
	xcrun clang -fobjc-arc -fmodules -O2 \
	  -isysroot "$$(xcrun --sdk iphoneos --show-sdk-path)" \
	  -target arm64-apple-ios11.0 \
	  -I"GeminiClient/App" -I"GeminiClient/Storage" -I"GeminiClient/Network" -I"GeminiClient/UI" \
	  GeminiClient/App/main.m \
	  GeminiClient/App/AppDelegate.m \
	  GeminiClient/Storage/ChatStore.m \
	  GeminiClient/Network/GeminiClientAPI.m \
	  GeminiClient/UI/ModelPickerViewController.m \
	  GeminiClient/UI/AppearanceViewController.m \
	  GeminiClient/UI/SettingsViewController.m \
	  GeminiClient/UI/ChatViewController.m \
	  -framework Foundation -framework UIKit \
	  -o "$(WORK_DIR)/Payload/$(APP_NAME).app/$(APP_NAME)"
	cp "GeminiClient/App/Info.plist" "$(WORK_DIR)/Payload/$(APP_NAME).app/Info.plist"
	cp "GeminiClient/App/harmony_bolt.png" "$(WORK_DIR)/Payload/$(APP_NAME).app/harmony_bolt.png"
	cp "GeminiClient/Assets.xcassets/AppIcon.appiconset/Icon-1024.png" "$(WORK_DIR)/Payload/$(APP_NAME).app/Icon-1024.png"
	/usr/libexec/PlistBuddy -c "Set :CFBundleExecutable $(APP_NAME)" "$(WORK_DIR)/Payload/$(APP_NAME).app/Info.plist"
	/usr/libexec/PlistBuddy -c "Set :CFBundleIconName AppIcon" "$(WORK_DIR)/Payload/$(APP_NAME).app/Info.plist" 2>/dev/null || true
	(cd "$(WORK_DIR)" && zip -qry "$(IPA_OUT)" Payload)
	@echo "Xuat thanh cong: $(IPA_OUT)"

clean:
	rm -rf "$(WORK_DIR)" "$(IPA_OUT)"
