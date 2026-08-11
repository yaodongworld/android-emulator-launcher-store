# Partner Center submission checklist

## Before packaging

- Create a Partner Center Windows developer account.
- Select **New product > MSIX or PWA app**.
- Reserve the product name **Android Emulator Launcher** or another approved name.
- Open **Product management > Product identity**.
- Copy the exact **Package/Identity/Name**, **Package/Identity/Publisher**, and **Package/Properties/PublisherDisplayName** values into `packaging/msix/StoreIdentity.json`.

## Package

- Upload the generated x64 `.msix` from `Delivery/Store/v1.0.3`.
- Offer the package only to **Windows 10 Desktop** and **Windows 11 Desktop** device families.
- Confirm package version `1.0.3.0`, architecture `x64`, and minimum OS `10.0.17763.0`.
- Explain the `runFullTrust` capability using the text in `store/listing/en-US.md`.

## Properties

- Category: **Developer tools**.
- This product does not access or collect personal information.
- Use the lowest applicable age rating; the app contains no online content or restricted material.
- Hardware: x64 PC capable of running the Android Emulator; hardware virtualization is recommended.

## Store listing

- Language: **English (United States)**.
- Copy the text from `store/listing/en-US.md`.
- Upload at least one PNG desktop screenshot from `store/listing/assets`.
- Upload `AppTileIcon-300x300.png` as the recommended 1:1 app tile icon.
- Privacy URL: `https://github.com/yaodongworld/android-emulator-launcher-store/blob/main/PRIVACY.md`.
- Support URL: `https://github.com/yaodongworld/android-emulator-launcher/issues`.
- Website: `https://github.com/yaodongworld/android-emulator-launcher`.
- Select the Microsoft Standard Application License Terms.

## Submission options

- Paste the certification notes from `store/listing/en-US.md`.
- For the first submission, leave **What's new in this version** blank.
- Choose whether to publish immediately after certification or hold for manual release.
- Review all validation messages before selecting **Submit for certification**.
