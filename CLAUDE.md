# serein-mac

The processor half of Serein — a native SwiftUI Mac app that reads from the shared iCloud ubiquity container (`iCloud.com.serein.app`).

## What This Is

The iOS app captures (voice, text, links, location) and writes to iCloud. This Mac app reads from that shared store, runs processing agents (transcription, OCR, enrichment), and provides a setup wizard for environment configuration.

## Stack

- Platform: macOS 15+ (Swift 6.2, SwiftUI)
- Dependency: `SereinCore` from the main Serein repo (via Swift Package Manager)
- iCloud container: `iCloud.com.serein.app`

## Commands

```bash
make build    # Build the package
make clean    # Clean build artifacts
make check    # Type-check build
```

To build in Xcode: open Package.swift, select "My Mac" as destination, build and run.

## Architecture

### Immutability Invariant

This app MUST NEVER modify source captures or stream events in the iCloud store. It only:
- Reads captures, streams, and objects
- Writes to `derived/` directory only

### Dependency on SereinCore

Uses `SereinCore` from the main repo for:
- `VaultLayout` — canonical store path computation
- `CanonicalJSON` — encoding helpers
- `DeterministicHash` — CAS verification

Does NOT import: `SereinKernel`, `SereinShell`, `SereinSim`, `SereinSensor`.

### Code Layout

```
SereinMac/
  Sources/
    SereinMacApp.swift          # App entry point + AppState
    ContentView.swift           # Sidebar navigation
    PreferencesView.swift       # Settings window
    SetupWizard/                # Multi-step setup flow
      SetupWizardView.swift
      ICloudCheckView.swift
      TranscriptionConfigView.swift
      EnvironmentCheckView.swift
      SetupCompleteView.swift
    StoreInspector/             # Read-only store viewer
      StoreInspectorView.swift
    Common/
      ICloudStoreAccess.swift   # Safe read-only store access
      Preferences.swift         # UserDefaults wrapper
```

### Entitlements

Mirrors the iOS app's iCloud entitlements:
- `iCloud.com.serein.app` ubiquity container
- `CloudDocuments` iCloud service
- App sandbox with network.client (for OpenAI API)
- files.user-selected.read-write (for local Whisper model)

## Development Notes

- Package dependency uses `branch: "main"` for fast iteration. Switch to tags when stable.
- The Mac app currently defines its own types for reading location events. Once `LocationEvent` Codable types are extracted from `SereinSensor` into `SereinCore` (no CoreLocation dependency), migrate to those shared types.
- Development team: Z3XZ94WPLT
