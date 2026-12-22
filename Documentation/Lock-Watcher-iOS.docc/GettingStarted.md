# Getting Started

Build, run and test the companion.

## Overview

You need Xcode 27 or later. The companion requires iOS 17.0 or later and uses the `Lock-Watcher-Companion` scheme.

1. Open `Lock-Watcher.xcodeproj` and select the `Lock-Watcher-Companion` scheme.
2. Run on a simulator to work on the interface. <doc:PreviewAndFixtures> shows how to fill it with data.
3. Run on an iPhone to receive alerts from a Mac, then follow <doc:Pairing>.

### Run the tests

Replace `<simulator-udid>` with an ID from `xcrun simctl list devices`:

```bash
# All companion tests
xcodebuild test -project Lock-Watcher.xcodeproj -scheme Lock-Watcher-Companion \
  -destination 'platform=iOS Simulator,id=<simulator-udid>'

# One test class
xcodebuild test -project Lock-Watcher.xcodeproj -scheme Lock-Watcher-Companion \
  -destination 'platform=iOS Simulator,id=<simulator-udid>' \
  -only-testing:Lock-WatcherCompanionTests/AlertInboxTests
```

The test bundle has no host app. It compiles `Shared/` and part of `Companion/Core` directly.

No automated test covers pairing with a real Mac. That flow needs both apps and a camera.

### Build this documentation

```bash
xcodebuild docbuild -project Lock-Watcher.xcodeproj -scheme Lock-Watcher-Companion \
  -destination 'generic/platform=iOS Simulator'
```

### Build configurations

| Configuration | `APS_ENVIRONMENT` | APNs environment |
|---|---|---|
| Debug | `development` | Sandbox |
| Release | `production` | Production |

The values are in `Configurations/companion/`. ``CompanionConfiguration`` reads the result at run time.

> Note: A companion that runs from Xcode in Debug pairs for the sandbox. A Release Mac app has no sandbox key, so it cannot send to that iPhone without an own key.

### Shared code

`Shared/` compiles into the Mac app and the companion. It holds the contracts that both apps must read in the same way: ``PairingPayload``, ``PushAlertPayload``, ``AlertTrigger``, ``APNsEnvironment`` and ``CloudCaptureContract``.
