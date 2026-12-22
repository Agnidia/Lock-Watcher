# ``Lock_Watcher_Companion``

An iPhone app that receives alerts from Lock-Watcher on your Mac and shows the captured photos.

## Overview

The companion is a small SwiftUI app for iOS 17.0 or later. It pairs with one Mac by QR code, keeps an inbox of alerts, and reads the photos that the Mac saved in iCloud. It cannot control the Mac.

| Tab | Purpose | Article |
|---|---|---|
| Alerts | Inbox and, for Pro, the alert detail | <doc:ReceivingAlerts>, <doc:AlertDetail> |
| Photos | Read-only grid of the captures in iCloud | <doc:PhotosViewer> |
| Pair | The QR code that the Mac scans | <doc:Pairing> |
| Pro | Plans, purchase and restore | <doc:ProPurchases> |

``CompanionContainer`` creates the models. The app delegate owns it, so the APNs callbacks and the interface share one set of models. On each activation the app registers for push again, collects delivered alerts, and refreshes the photos and the Pro status.

## Topics

### Essentials

- <doc:GettingStarted>
- <doc:Entitlements>
- ``CompanionApp``
- ``CompanionAppDelegate``
- ``CompanionContainer``

### Alerts

- <doc:Pairing>
- <doc:ReceivingAlerts>
- <doc:AlertDetail>

### Photos

- <doc:PhotosViewer>

### Pro

- <doc:ProPurchases>

### Navigation

- ``CompanionRootView``
- ``CompanionNavigation``
- ``CompanionTab``

### Development

- <doc:PreviewAndFixtures>
