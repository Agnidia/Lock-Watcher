![Lock-Watcher logo](logo.png)

# Lock-Watcher

**Catch whoever touches your Mac.** Lock-Watcher is a macOS menu bar app that takes a photo or a short silent video when someone wakes, unlocks or handles your Mac. It keeps the capture on the Mac and can send it to your own cloud or iPhone.

[Download on the Mac App Store](https://apps.apple.com/app/lock-watcher/id1583462846)

## Screenshots

### macOS

<table>
  <tr>
    <td align="center"><a href="AppStore/screenshots/en-US/APP_DESKTOP/01.png"><img src="AppStore/screenshots/en-US/APP_DESKTOP/01.png" width="420" alt="Menu bar popover with the last snapshot and the capture history"></a><br>Captures</td>
    <td align="center"><a href="AppStore/screenshots/en-US/APP_DESKTOP/02.png"><img src="AppStore/screenshots/en-US/APP_DESKTOP/02.png" width="420" alt="Capture settings with photo or video, quality and size"></a><br>Photo or video</td>
  </tr>
  <tr>
    <td align="center"><a href="AppStore/screenshots/en-US/APP_DESKTOP/03.png"><img src="AppStore/screenshots/en-US/APP_DESKTOP/03.png" width="420" alt="Trigger settings with one switch per trigger"></a><br>Triggers</td>
    <td align="center"><a href="AppStore/screenshots/en-US/APP_DESKTOP/04.png"><img src="AppStore/screenshots/en-US/APP_DESKTOP/04.png" width="420" alt="Sync settings with iCloud, Dropbox and file retention"></a><br>Sync</td>
  </tr>
  <tr>
    <td align="center"><a href="AppStore/screenshots/en-US/APP_DESKTOP/05.png"><img src="AppStore/screenshots/en-US/APP_DESKTOP/05.png" width="420" alt="Notification settings with a paired iPhone"></a><br>iPhone alerts</td>
    <td></td>
  </tr>
</table>

### iPhone companion

<table>
  <tr>
    <td align="center"><a href="AppStore/screenshots/en-US/APP_IPHONE_69/01-alerts.png"><img src="AppStore/screenshots/en-US/APP_IPHONE_69/01-alerts.png" width="200" alt="Alert inbox"></a><br>Alerts</td>
    <td align="center"><a href="AppStore/screenshots/en-US/APP_IPHONE_69/02-alerts-dark.png"><img src="AppStore/screenshots/en-US/APP_IPHONE_69/02-alerts-dark.png" width="200" alt="Alert inbox in dark mode"></a><br>Dark mode</td>
    <td align="center"><a href="AppStore/screenshots/en-US/APP_IPHONE_69/03-alert-detail-top.png"><img src="AppStore/screenshots/en-US/APP_IPHONE_69/03-alert-detail-top.png" width="200" alt="Alert detail with the time and a map of the location"></a><br>Alert detail</td>
    <td align="center"><a href="AppStore/screenshots/en-US/APP_IPHONE_69/04-alert-detail-middle.png"><img src="AppStore/screenshots/en-US/APP_IPHONE_69/04-alert-detail-middle.png" width="200" alt="Alert detail in dark mode with the location, IP address and trace route"></a><br>Network</td>
  </tr>
  <tr>
    <td align="center"><a href="AppStore/screenshots/en-US/APP_IPHONE_69/05-alert-detail-bottom.png"><img src="AppStore/screenshots/en-US/APP_IPHONE_69/05-alert-detail-bottom.png" width="200" alt="Alert detail with the trace route and the captured photo"></a><br>Capture</td>
    <td align="center"><a href="AppStore/screenshots/en-US/APP_IPHONE_69/06-photos.png"><img src="AppStore/screenshots/en-US/APP_IPHONE_69/06-photos.png" width="200" alt="Grid of the captures in iCloud"></a><br>Photos</td>
    <td align="center"><a href="AppStore/screenshots/en-US/APP_IPHONE_69/07-photo-detail.png"><img src="AppStore/screenshots/en-US/APP_IPHONE_69/07-photo-detail.png" width="200" alt="One capture on the full screen"></a><br>Photo</td>
    <td></td>
  </tr>
</table>

## Features

- **Triggers**: wake-up, login, battery power, USB mount, and display, location or input changes while locked. The direct build adds wrong passwords.
- **Capture**: a photo, or a silent video of 1–5 seconds, with adjustable size and quality.
- **Details**: optional location, IP address and trace route.
- **Delivery**: iCloud Drive, Dropbox, local notifications and iPhone push alerts. The direct build adds Mail.
- **Retention**: local files stay for 1 year, 1 month or 1 week, or until the upload is confirmed.
- **Protection**: a password, Touch ID or Apple Watch opens the capture history.

Push alerts are off by default. They go through Apple's servers and are not end-to-end encrypted; read [Privacy of an alert](Documentation/Lock-Watcher-macOS.docc/PushAlerts.md#privacy-of-an-alert) first.

## Requirements

- macOS 15.0 or later and a camera
- iOS 17.0 or later for the companion
- Xcode 27 or later and Swift 6.4 for development

## Build

| Scheme | Product |
|---|---|
| `Lock-Watcher` | Mac App Store build |
| `Lock-Watcher-non-mas` | Direct build with the wrong-password trigger and Mail |
| `Lock-Watcher-Companion` | iPhone companion |

```bash
xcodebuild -project Lock-Watcher.xcodeproj -scheme Lock-Watcher -configuration Debug build
xcodebuild test -project Lock-Watcher.xcodeproj -scheme Lock-Watcher -destination 'platform=macOS'
swiftformat .
```

## Documentation

In Xcode, choose Product > Build Documentation, or read the articles here:

| Topic | macOS app | iPhone companion |
|---|---|---|
| Start | [Overview](Documentation/Lock-Watcher-macOS.docc/Lock_Watcher.md), [Getting Started](Documentation/Lock-Watcher-macOS.docc/GettingStarted.md) | [Overview](Documentation/Lock-Watcher-iOS.docc/Lock_Watcher_Companion.md), [Getting Started](Documentation/Lock-Watcher-iOS.docc/GettingStarted.md) |
| Design | [Architecture](Documentation/Lock-Watcher-macOS.docc/Architecture.md), [Triggers](Documentation/Lock-Watcher-macOS.docc/Triggers.md) | [Receiving Alerts](Documentation/Lock-Watcher-iOS.docc/ReceivingAlerts.md), [Photos](Documentation/Lock-Watcher-iOS.docc/PhotosViewer.md) |
| Push alerts | [Push Alerts](Documentation/Lock-Watcher-macOS.docc/PushAlerts.md), [APNs keys](Documentation/Lock-Watcher-macOS.docc/APNsKeyManagement.md) | [Pairing](Documentation/Lock-Watcher-iOS.docc/Pairing.md), [Entitlements](Documentation/Lock-Watcher-iOS.docc/Entitlements.md) |
| Privacy | [Security and Privacy](Documentation/Lock-Watcher-macOS.docc/SecurityAndPrivacy.md) | [Protect the history](Documentation/Lock-Watcher-iOS.docc/ReceivingAlerts.md#protect-the-history) |

[AGENTS.md](AGENTS.md) holds the development rules. Commits follow [Conventional Commits](https://www.conventionalcommits.org/).

## License and contact

Copyright 2025 Agnidia. All rights reserved. See [LICENSE](LICENSE).

Create an issue in this repository, or write to info@agnidia.dev.
