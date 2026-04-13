# HRM — Claude Code Notes

Native macOS menu bar app implementing Home Row Mods via a global `CGEventTap`. SwiftPM-based; no `.xcodeproj`.

## Build

- Dev: `swift run` (the terminal app needs Accessibility permission) or `open Package.swift` in Xcode.
- Release + notarize: `scripts/release.sh` (upstream maintainer only — hardcoded Developer ID).
- Personal install: `scripts/install-local.sh` (local Apple Development signing, no notarization). Auto-detects keychain identity; override with `SIGNING_IDENTITY`.

## Testing

`swift test` — unit tests live in `Tests/HRMTests/`. Run before every PR.

## Code layout

- `Sources/HRM/App/` — app entry (`HRMApp`, `AppDelegate`, `AppState`, `UpdateChecker`, `AccessibilityManager`).
- `Sources/HRM/Engine/` — tap-hold state machine (`KeyStateMachine`, `TapHoldEngine`, `EventBuffer`, `EventSynthesizer`).
- `Sources/HRM/EventTap/` — `CGEventTap` wiring (`EventTapManager`, `EventTapCallback`).
- `Sources/HRM/Model/` — `Configuration`, `KeyBinding`, `KeyPosition`, `KeyCode`, `Modifier`.
- `Sources/HRM/Persistence/` — `ConfigurationStore` (UserDefaults), `DefaultConfiguration`.
- `Sources/HRM/UI/` — SwiftUI panel views (`MenuBarPanelView`, `KeyBindingDetailView`, `KeyboardRowView`, `KeycapView`).

## Gotchas

- **Accessibility permission is per-binary.** Debug builds in DerivedData and `/Applications/HRM.app` are separate TCC entries. They coexist fine but must be granted independently.
- **Only one HRM can run at a time.** Quit `/Applications/HRM.app` before `swift run` or Xcode debug — both try to claim the same global event tap.
- **Bundle ID is `com.wontaeyang.HRM`.** TCC tracks by bundle ID + signature; changing either resets the Accessibility grant.
- **macOS 26 sizing.** `ScrollView` inside `MenuBarExtra(.window)` has no intrinsic height and collapses. Size panels with an intrinsic `VStack` + `.fixedSize(horizontal: false, vertical: true)`.

## Fork workflow

`main` tracks `upstream/main` exactly — rebase, never merge upstream. Personal tooling (this file, `install-local.sh`) lives on the `local` branch, rebased on `main`. Fix/feature branches start from `main` and PR to `upstream/main`.
