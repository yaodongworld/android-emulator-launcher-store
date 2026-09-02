# Android Emulator Launcher — Microsoft Store Packaging

This repository contains only the MSIX packaging, Store assets, listing copy, privacy policy, validation notes, and Partner Center submission materials for Android Emulator Launcher.

The native C++ executable is developed and versioned separately in:

https://github.com/yaodongworld/android-emulator-launcher

No C++ application source code is copied into this project. The packaging script accepts an explicit `-ExePath` and packages that already-built executable.

The two projects have independent version control and release histories. Building a Store package never modifies the native C++ repository.

## Build the Store package

1. Reserve the app name in Partner Center.
2. Copy `packaging/msix/StoreIdentity.example.json` to `packaging/msix/StoreIdentity.json`.
3. Enter the exact identity values from **Partner Center > Product management > Product identity**.
4. Generate visual assets:

   ```powershell
   .\packaging\msix\Generate-Assets.ps1
   ```

5. Build the unsigned Store submission package:

   ```powershell
   .\packaging\msix\Build-MSIX.ps1 `
     -Version 1.1.0.0 `
     -ExePath "C:\path\to\Android Emulator Launcher v1.1.0.exe"
   ```

Microsoft Store signs the production MSIX after certification. A separate development certificate is required only for local installation testing.

## Prepare Store screenshots

Store screenshots are generated independently from verified UI captures. Optional crop rectangles use `X,Y,Width,Height` pixel coordinates and are useful when a capture contains desktop margins.

```powershell
.\store\Prepare-ListingAssets.ps1 `
  -DarkScreenshot "C:\path\to\dark.png" `
  -LightScreenshot "C:\path\to\light.png" `
  -DarkCrop "16,8,1317,1218" `
  -LightCrop "16,8,1317,1218"
```

The generated screenshots use a 1920 x 1080 Fluent presentation layout with the real application window, English feature copy, and separate light and dark treatments.
