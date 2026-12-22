# ``Lock_Watcher``

A macOS menu bar app that takes a photo or a short silent video when someone touches your Mac.

## Overview

Lock-Watcher watches system events such as wake-up, unlock, USB mounts and input at the lock screen. When an enabled event fires, the app captures from the camera, adds the details that the owner allowed, and sends the record to the enabled channels.

The app has no main window. A status bar item opens a popover with the latest captures, and a settings window controls triggers, capture, storage and notifications.

| Area | What the app does | Article |
|---|---|---|
| Detect | Runs one listener per enabled trigger | <doc:Triggers> |
| Capture | Takes a photo, or a silent video of 1–5 seconds | <doc:CapturePipeline> |
| Deliver | Sends to iCloud, Dropbox, Mail, a local notification or a paired iPhone | <doc:OutputChannels> |
| Keep | Stores a short history and removes old files | <doc:StorageAndRetention> |
| Protect | Locks the popover behind a password or biometrics | <doc:SecurityAndPrivacy> |

The iPhone companion has its own catalog, `Documentation/Lock-Watcher-iOS.docc`.

## Topics

### Essentials

- <doc:GettingStarted>
- <doc:Architecture>
- <doc:Settings>

### Detection and capture

- <doc:Triggers>
- <doc:CapturePipeline>
- ``TriggerManager``
- ``ThiefManager``

### Delivery and storage

- <doc:OutputChannels>
- <doc:StorageAndRetention>
- ``NotificationManager``
- ``DatabaseManager``

### iPhone push alerts

- <doc:PushAlerts>
- <doc:APNsKeyManagement>

### Security

- <doc:SecurityAndPrivacy>

### Development

- <doc:DebugLaunchVariables>
