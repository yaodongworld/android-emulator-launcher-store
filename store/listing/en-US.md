# Microsoft Store listing — en-US

## Product name

Android Emulator Launcher

## Short description

Quickly find, start, position, and stop Android Virtual Devices from a lightweight native Windows launcher.

## Description

Android Emulator Launcher is a lightweight native Windows utility for developers who work with Android Virtual Devices.

The launcher automatically discovers AVDs installed through the local Android SDK. Select a virtual device, choose Quick Boot or Cold Boot, and start it with a clear progress indicator and activity log. If an emulator is already running, the launcher prevents duplicate starts and provides a Stop Emulator action instead.

The Android Emulator window is positioned within the upper-right work area of the current display, with its controls kept on screen. The launcher also disables the selected AVD skin before startup for a consistent emulator layout.

The application follows the Windows light or dark app theme, supports Windows 10 and Windows 11, and contains no advertising, analytics, telemetry, accounts, or network communication.

Requires Android Studio or the Android SDK Emulator to be installed separately. Android Emulator Launcher is an independent open-source project and is not affiliated with or endorsed by Google LLC. Android is a trademark of Google LLC.

## Product features

1. Automatically discovers installed Android Virtual Devices
2. Quick Boot and Cold Boot modes
3. Prevents duplicate emulator launches
4. Stops a running emulator from the launcher
5. Keeps the emulator window within the upper-right screen work area
6. Disables AVD skins before startup
7. Windows light and dark theme support
8. Detailed, user-friendly activity log
9. Lightweight native x64 application
10. No advertising, telemetry, accounts, or network communication

## Search terms

Android emulator; AVD; Android Studio; developer tools; emulator launcher; virtual device

## Suggested category

Developer tools

## Support URL

https://github.com/yaodongworld/android-emulator-launcher/issues

## Privacy policy URL

https://github.com/yaodongworld/android-emulator-launcher-store/blob/main/PRIVACY.md

## Website

https://github.com/yaodongworld/android-emulator-launcher

## Copyright and trademark information

Copyright © 2026 yaodongworld. Android is a trademark of Google LLC. This application is not affiliated with or endorsed by Google LLC.

## Applicable license terms

Use the Microsoft Standard Application License Terms in Partner Center.

## Screenshot captions

1. Choose an installed Android Virtual Device and select Quick Boot or Cold Boot in dark mode.
2. View running-device status and stop an active emulator in the Windows light theme.

## Notes for certification

This is a native x64 Win32 desktop application packaged as MSIX with the `runFullTrust` restricted capability. The capability is required because the application discovers Android SDK files and AVD configuration under the current user's profile, invokes the locally installed `emulator.exe` and `adb.exe`, updates the selected AVD configuration to disable its skin, enumerates the Android Emulator top-level window, and positions that window within the current monitor work area.

The application does not download or install Android SDK components. Testers must install Android Studio or the Android SDK Emulator and create at least one AVD before testing launch functionality. When no AVD is present, the app displays a user-friendly error and remains stable.

The application contains no network communication, accounts, advertising, analytics, telemetry, background services, drivers, shell extensions, or elevation requests.
