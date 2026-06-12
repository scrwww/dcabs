SDK_LOCATIONS+= $(ANDROID_HOME) $(ANDROID_SDK_ROOT) ~/Android/Sdk $(HOME)/Library/Android/sdk
SDK?= $(firstword $(foreach dir, $(SDK_LOCATIONS), $(wildcard $(dir))))
NDK?= $(firstword $(ANDROID_NDK) $(ANDROID_NDK_HOME) $(wildcard $(SDK)/ndk/*) $(wildcard $(SDK)/ndk-bundle/*))
BUILD_TOOLS?= $(lastword $(wildcard $(SDK)/build-tools/*))

APP_NAME= table
ANDROID_API_VER= 34
PACKAGE_NAME= com.scrwww.raylibapp
ACTIVITY_NAME= android.app.NativeActivity

BUILD_DIR= build
APK_STAGE_DIR= $(BUILD_DIR)/apk_stage
LIB_DIR= $(APK_STAGE_DIR)/lib/arm64-v8a

APK= $(APP_NAME).apk
LIB_SO= $(LIB_DIR)/libmain.so
KEYSTORE= keystore.keystore

CC= $(NDK)/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android$(ANDROID_API_VER)-clang
AAPT= $(BUILD_TOOLS)/aapt
ZIPALIGN= $(BUILD_TOOLS)/zipalign
APK_SIGNER= $(BUILD_TOOLS)/apksigner
ADB= $(SDK)/platform-tools/adb

SYSROOT= $(NDK)/toolchains/llvm/prebuilt/linux-x86_64/sysroot

CFLAGS= -ffunction-sections -fdata-sections -O3 -Wall -DPLATFORM_ANDROID
INCLUDES= -I./include \
          -I$(SYSROOT)/usr/include \
          -I$(NDK)/sources/android/native_app_glue

LDFLAGS= -Wl,--gc-sections -shared \
          -L./lib/arm64-v8a -L./include \
          -Wl,--wrap=fopen \
          -Wl,--whole-archive -lraylib -Wl,--no-whole-archive \
          -llog -landroid -lEGL -lGLESv2 -lOpenSLES -lm

.PHONY: all run clean distclean raylib clean-raylib info

all: $(APK)

$(APK): $(LIB_SO) AndroidManifest.xml $(KEYSTORE) $(wildcard assets/*)
	@echo "Making APK archive.."
	@$(AAPT) package -f -M AndroidManifest.xml -S res -A assets \
		-I $(SDK)/platforms/android-$(ANDROID_API_VER)/android.jar \
		-F $(BUILD_DIR)/unsigned.apk $(APK_STAGE_DIR)
	
	@echo "Aligning APK"
	@$(ZIPALIGN) -f 4 $(BUILD_DIR)/unsigned.apk $(BUILD_DIR)/aligned.apk
	
	@echo "Signing APK"
	@$(APK_SIGNER) sign --ks $(KEYSTORE) --ks-pass pass:password --out $(APK) $(BUILD_DIR)/aligned.apk
	@rm $(BUILD_DIR)/unsigned.apk $(BUILD_DIR)/aligned.apk
	@echo "Built $(APK)"

$(LIB_SO): src/main.c | $(LIB_DIR)
	@echo "Compiling native library..."
	@$(CC) $(CFLAGS) $(INCLUDES) $< $(LDFLAGS) -o $@

$(LIB_DIR):
	@mkdir -p $@

$(KEYSTORE):
	@echo "Keystore not found. Generating a temporary debug key..."
	@keytool -genkey -v -keystore $(KEYSTORE) \
		-alias my-key-alias -keyalg RSA -keysize 2048 -validity 10000 \
		-storepass password -keypass password \
		-dname "CN=Development, OU=Dev, O=Dev, L=Dev, S=Dev, C=US"

run: $(APK)                  
	-$(ADB) uninstall $(PACKAGE_NAME)
	@echo "Installing $(APK)..."
	@$(ADB) install -r -d -g --no-incremental $(APK)
	@echo "Starting..."
	@$(ADB) shell am start -n $(PACKAGE_NAME)/$(ACTIVITY_NAME)

clean:
	rm -rf $(BUILD_DIR) $(APK)

distclean: clean
	rm -f $(KEYSTORE)

# Fixed to compile cleanly directly inside your modified include/ directory
raylib:
	cd include && make PLATFORM=PLATFORM_ANDROID ANDROID_NDK=$(NDK) ANDROID_ARCH=arm64

# Cleans up intermediate build objects generated inside your include folder
clean-raylib:
	cd include && make clean

info:
	@echo "SDK= $(SDK)"
	@echo "NDK= $(NDK)"
	@echo "BUILD_TOOL= $(BUILD_TOOLS)"
	@echo "AAPT= $(AAPT)"
	@echo "ZIPALIGN= $(ZIPALIGN)"
	@echo "APK_SIGNER= $(APK_SIGNER)"
	@echo "ADB= $(ADB)"
