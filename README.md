# Passes by SUR

A simple, private iOS app for loyalty cards, tickets and passes.
No account, no tracking. Everything stays on your phone.

## Features

- Scan a card's code with the camera, or type the number in
- Shows EAN-13, Code 128, QR, Aztec and PDF417 codes, at full brightness for the till
- Photos for each pass (front, back, conditions)
- Pin favourites to Home, plus a "Most used" tile
- Search by name and notes
- Share one pass or all of them as a `.passes` file; import with duplicate detection
- Optional Face ID lock
- Light and dark mode

## Privacy

Passes collects no data. There's no account, no analytics and no network connection.
Your passes live only in the app's storage on your iPhone, and in files you choose to share.

## Requirements

- iOS 27.2 or later
- Xcode 27 to build

## Building

1. Clone the repo and open `Passes.xcodeproj`.
2. Under Signing & Capabilities, choose your own Team and change the Bundle Identifier.
3. Run on a device (the camera and brightness features need a real iPhone).

## App Store

https://apps.apple.com/cz/app/passes-loyalty-cards-tickets/id6843033337

## Licence

Source-available under the [PolyForm Noncommercial License 1.0.0](LICENSE.md).
You may read, learn from and modify the code for non-commercial purposes.
Selling it or using it in a paid product requires permission.

The Archivo font is licensed under the SIL Open Font License (see `Passes/Fonts/OFL.txt`).

---

Made by [SUR](https://madebysur.com) · Caramelo Universe s.r.o.