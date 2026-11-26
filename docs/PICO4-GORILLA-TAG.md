# Gorilla Tag on the original Pico 4

This unofficial GamePort 0.9.5 preview installs the Steam Android build of Gorilla Tag for standalone play. Each player signs into Steam and downloads the game from their own library. Credit for the launcher and its existing patches belongs to the [GamePort project](https://github.com/gameport-project/gameport-app).

## Easy Windows setup

You need an original Pico 4, a Windows PC, a USB data cable and Gorilla Tag in your Steam library.

1. On your PC, [download the Windows setup ZIP](https://github.com/realazcornflakes/gameport-pico-gt/releases/download/pico4-preview1/GamePort-Pico-GT-Windows-Setup.zip). Right-click it, choose **Extract All**, then double-click **START HERE** in the extracted folder.
2. Plug in the headset and accept **Allow USB debugging**. The setup window explains how to enable debugging if your Pico needs it.
3. In the headset, open **GamePort Pico GT**, sign in to Steam, install **Gorilla Tag** and accept the patch prompt. Leave the USB cable connected until the PC says **Ready!** Then unplug and play from GamePort Pico GT.

## What was tested

One original Pico 4 (A8110, Pico OS 5.13.8) ran Gorilla Tag 1.1.152 in multiplayer. The tester saw scrambled graphics and intermittent startup crashes. After opting the game into Pico's preinstalled v767 graphics driver, the tester reported clear graphics and a successful launch after reboot. The development build also had three Vulkan-related Unity options disabled. We did not isolate the effect of each option. Pico 4 Ultra compatibility is unverified.

The public preview uses its own launcher and game package names. The successful multiplayer test used the development package names. This preview is independent of Another Axiom, Valve, PICO and upstream GamePort.

## Manual Windows setup

1. Download the launcher APK and `pico4-gorilla-driver.ps1` from this preview release. Install Google's [Android SDK Platform Tools](https://developer.android.com/tools/releases/platform-tools). The commands below assume `adb` is on your PATH.
2. Connect the Pico over USB with USB debugging enabled. Accept the debugging prompt in the headset. Run `adb devices` and check that the headset shows as `device`.
3. In the download folder, run `adb install -r GamePort-Pico-GT-preview1.apk`. Open **GamePort Pico GT**, sign in to Steam, install Gorilla Tag and accept the patch installation prompt.
4. Close Gorilla Tag. In the same folder, run the setup script:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\pico4-gorilla-driver.ps1 -Action Enable
   ```

   This PowerShell policy applies to that invocation. The script checks the headset model, installed game and driver version, then updates Android's per-app driver list. To use a specific copy of ADB, append `-Adb "C:\platform-tools\adb.exe"`. For multiple connected devices, append `-Serial YOUR_PICO_SERIAL`.
5. Open Gorilla Tag from GamePort Pico GT. Try a lobby, check textures and movement with both controllers, then relaunch after a headset restart. USB is only needed for setup.

## Check or undo

Run the same script with `-Action Status` to inspect the selection. Use `-Action Undo` to remove this fork's game from the driver list, then restart the game. These commands preserve other games' selections.

## Build the launcher

From the tagged source, use the project's Android SDK and Gradle setup:

```powershell
.\gradlew.bat :core:patch:testDebugUnitTest :app:assembleRelease "-PversionNameSuffix=-pico4-preview1"
```

The unsigned launcher is produced in `app/build/outputs/apk/release/`. Sign your own builds with Android's `apksigner`. Source and license details for the upstream components are in [DEVELOPMENT.md](DEVELOPMENT.md) and [LICENSE](../LICENSE).
