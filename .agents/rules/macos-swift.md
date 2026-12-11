---
trigger: always_on
---

# macOS Swift Rules

- Target macOS 15+ using SwiftUI and AppKit (`NSPanel`, `NSWindow`, `NSColor`). Never import or use UIKit (`UIView`, `UIColor`).
- Keep code modular across separate files: `TimerEngine.swift`, `FloatingPanelController.swift`, `SoundManager.swift`, and `ContentView.swift`.
- Calculate countdown time using `Date.now` against a target `endDate` so the timer never drifts when minimized or reduced.
- Always verify changes by running `xcodebuild -scheme GlobalPillTimer build` in the terminal before finishing.
