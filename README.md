# The Dumb C Android Build System

This is a buildsystem made with `make` and Android NDK tools to create Android
applications entirely in C, completely bypassing the need for Android Studio,
Gradle, or Java.

Why? Because, why not?

This project was inspired by [rawdrawandroid](https://github.com/cnlohr/rawdrawandroid/).

## What it does

* Zero Java and Android Studio overhead: Skips the need to download slow Android Studio
* The entire raylib engine source structure is
  embedded directly inside the ./include workspace directory.
* Automatically checks modified source and asset
  directories, builds a signed APK archive, and installs it onto your phone over
  ADB really fast.

## Dependencies

Google distributes the command-line tools as a standalone package without
requiring a bloated IDE installation. This is to install the required things to
build APK's and signing them.

### 1. Download and Extract the commandline-tools

1. Go to https://developer.android.com/studio#command-tools
2. Download the zip archive matching your operating system.
3. Google's zip file has weird structure. To prevent errors
   during installation, you must nest the directory array exactly how the
   internal manager expects (cmdline-tools/latest). Run these commands to
   do this:

```sh
export ANDROID_HOME=$HOME/Android/Sdk
mkdir -p $ANDROID_HOME

unzip commandlinetools-linux-*_latest.zip -d /tmp/cmdline-setup

mkdir -p $ANDROID_HOME/cmdline-tools/latest

mv /tmp/cmdline-setup/cmdline-tools/* $ANDROID_HOME/cmdline-tools/latest/
rm -rf /tmp/cmdline-setup

```

```text
$HOME/Android/Sdk/
└── cmdline-tools/
    └── latest/
        ├── bin/             <-- Contains the sdkmanager binary execution engine
        ├── lib/
        └── source.properties

```

### 2. Install Dependencies

To install required tools:

```sh
$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager \
    "platforms;android-34" \
    "build-tools;34.0.0" \
    "ndk;26.1.10909125" \
    "platform-tools"

```

Of course, if you prefer to install it in another path, make sure to change the Makefile


### 3. Accept Legal Licenses

Because these are binaries downloaded directly from Google servers,
they will be blocked from running until you officially sign off on their terms.

Run this to accept all agreements:

```sh
yes | $ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager --licenses

```

### 4. Set Env (this is optional btw)

To run tools like adb or sdkmanager from anywhere in your shell,
add these paths to the bottom of your shell profile (~/.bashrc,
~/.zshrc or the fishy one):

```sh
export ANDROID_HOME=$HOME/Android/Sdk
export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/build-tools/34.0.0

```

---

## Project Layout

```text
.
├── AndroidManifest.xml       # Application permissions, configurations & entry targets
├── Makefile                  # Automated build script
├── src/
│   └── main.c                # App main file
├── include/                  # headers & raylib engine source
├── assets/                   # App assets dir (textures, fonts, audio maps)
│   └── dirt.png              # Sample texture asset
└── res/                      # Mandatory empty dir required for AAPT resource mapping

```

---

## Building

Before launching, connect your physical device via adb (usb or wifi) and ensure USB
Debugging is on inside your phone's Developer Options.

### Compiling Raylib for phone

Because raylib engine source code lives inside your ./include, we
cross-compile for ARM64 mobile system devices by running:

```sh
make raylib

```

This builds and drops libraylib.a natively insid  include/.
This is only done once.

### Build, Install, and Run

To compile, install to phone by adb and run:

```sh
make run

```

### Step 3: Reset Build Artifact Caches

```sh
make clean         # To clean build/ outputs and APK packages
make clean-raylib  # Cleans .o files in include/
```
