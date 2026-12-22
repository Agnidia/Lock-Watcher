# Pairing with a Mac

Turn the APNs device token into a QR code that the Mac can scan.

## Overview

The Pair tab asks for notification permission, registers with APNs and shows a QR code. The Mac scans the code and stores the pairing in its Keychain. No data goes back to the iPhone.

1. Open the Pair tab and allow notifications.
2. On the Mac, open Settings > Notifications, turn on "Push alerts to iPhone" and click "Pair iPhone…".
3. Hold the QR code in front of the Mac camera.

> Warning: The code carries the device token of this iPhone. Show it only to your own Mac.

### Registration states

``PushRegistrationModel`` drives the tab:

| State | Meaning |
|---|---|
| `needsAuthorization` | The app has not asked for permission yet |
| `denied` | The user refused notifications |
| `registering` | The app waits for the device token |
| `ready` | The payload for the QR code is available |
| `failed` | APNs gave no token, or the token was not valid |

APNs can replace the token at any time. The app keeps the token in memory only and registers on each activation. If the Mac reports that the iPhone no longer accepts alerts, scan the code again.

### The payload

``PairingPayload`` validates every field and creates the text of the code:

```swift
let payload = try PairingPayload(
    token: String(repeating: "ab", count: 32),
    environment: .sandbox,
    topic: "com.igrsoft.Lock-Watcher"
)
let image = QRCodeRenderer.image(for: payload.qrString)
```

The text has this form:

```
lockwatcher://pair?v=1&token=<device token hex>&env=<sandbox|production>&topic=<bundle ID>
```

The `lockwatcher` scheme is not registered with the system, so a link of this form does not open an app.

## Topics

### Registration

- ``PushRegistrationModel``
- ``RemoteNotificationRegistering``
- ``LiveRemoteNotificationRegistrar``
- ``CompanionConfiguration``

### Pairing code

- ``PairingPayload``
- ``PairingPayloadError``
- ``APNsEnvironment``
- ``QRCodeRenderer``

### Interface

- ``PairView``
