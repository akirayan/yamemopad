# YaMemoPad

**Yet Another Memo Pad** — my first iPhone app, working similar to the Daiso electronic memo pad (ダイソー電子メモパッド, ¥330).

A minimal handwriting memo pad: a full-screen canvas, a pen whose line width follows pressure, and just two small buttons — **CLEAR** in the center and **SAVE** on the right. The look is a black background with bright fluorescent-green ink, like an old phosphor terminal.

![YaMemoPad v1](docs/screenshot-v1.png)

## Features

- Full-screen handwriting canvas (PencilKit)
- Line width varies with pen pressure (Apple Pencil on a real device)
- **CLEAR** — erase everything with one tap
- **SAVE** — save the memo to the Photos app (background colour included)
  - Silent on success; an alert is shown only if saving fails
- No lock function yet (planned as a later option)

## Requirements

- iOS 17 or later
- Xcode (developed with Swift 6.4 / SwiftUI)

Verified in the iOS Simulator (iPhone 17 and iPhone 15 Pro Max, iOS 27.2): drawing, erase, and save-to-Photos all work. Real-device verification of pressure-sensitive line width is still pending.

## Build & Run

1. Clone this repository.
2. Open `yamemopad.xcodeproj` in Xcode.
3. Select a simulator (or your iPhone) as the run destination and press Run.

Note: the photo-library usage description (`NSPhotoLibraryAddUsageDescription`) is set via the target's Build Settings (`INFOPLIST_KEY_...`), because this project uses a generated Info.plist.

## Status

- **v1** — draw / erase / save working in the Simulator, pushed 2026-12-08
- Next version candidate: grey out the SAVE button after a successful save, and re-enable it when the drawing changes
