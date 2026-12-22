# iPhone Push Alerts

Send each capture as a time-sensitive alert to one paired iPhone.

## Overview

The Mac sends the alert straight to Apple Push Notification service (APNs). There is no server in between. The feature is off by default. The iPhone runs the Lock-Watcher Companion app, which needs iOS 17.0 or later.

### Pair an iPhone

1. Run the companion on the iPhone. Its Pair tab shows a QR code.
2. On the Mac, open Settings > Notifications and turn on "Push alerts to iPhone".
3. Click "Pair iPhone…".
4. Hold the QR code in front of the Mac camera.

One minute after launch, ``CompanionPromptManager`` invites the owner to get the companion. It does this once, and only if no iPhone is paired.

The QR code has this form:

```
lockwatcher://pair?v=1&token=<device token hex>&env=<sandbox|production>&topic=<bundle ID>
```

> Warning: The QR code carries the device token. Show it only to the owner.

A scanned code is untrusted text. ``PairingPayload`` returns a complete payload or a typed error:

```swift
do {
    let payload = try PairingPayload.parse(scannedText)
    print(payload.environment.rawValue)
} catch {
    print("Not a usable pairing code: \(error)")
}
```

The Mac also refuses a code whose topic is not the expected companion bundle ID.

### Re-pair and Forget iPhone

"Forget iPhone" removes the pairing and keeps the owner's own key.

"Re-pair iPhone" appears in two cases:

- The pairing topic no longer matches the signing topic, for example after the own key changed.
- APNs answers `400 BadDeviceToken` or `410` for the device token.

### Options

| Option | Where | Default | Effect |
|---|---|---|---|
| `isSendPushEnable` | Settings > Notifications, "Push alerts to iPhone" | `false` | Sends each capture as an alert |
| Key ID, Team ID, bundle ID, private key | "Own APNs key (advanced)" | Empty | Replaces the embedded key for both environments |
| `COMPANION_BUNDLE_ID` | `Configurations/base.xcconfig` | `com.igrsoft.Lock-Watcher` | Companion bundle ID and APNs topic |

The key options for CI are in <doc:APNsKeyManagement>.

### Delivery

``PushNotifier`` signs in with a token from ``APNsClient`` and sends the alert.

| APNs answer | Result |
|---|---|
| `200` | Accepted. This does not prove that the iPhone showed the alert |
| `400 BadDeviceToken`, `410` | The pairing needs repair |
| `403 ExpiredProviderToken` | The app signs a new token and tries once more |
| `429`, `500`, `503` | Up to 3 attempts in total, with waits of 1 s and 2 s |
| Other | Fails at once |

If the network is down, the alert waits in ``PushOutbox``. The outbox is in memory only, so location and IP data do not rest on disk. Alerts that are queued when the app quits are lost.

| Limit | Value | Source |
|---|---|---|
| Outbox capacity | 20 alerts | `PushOutbox.capacity` |
| Alert expiry | 3600 s after creation | `PushNotifier.expirationInterval` |
| Retry delay if the network looks usable but the send failed | 30 s | `PushNotifier.onlineRetryDelay` |
| Request timeout | 15 s | `URLSessionAPNsTransport` |
| Payload size | 4096 bytes | `PushAlertPayload.maxBytes` |
| Payload target after the trace route is trimmed | 3800 bytes | `PushAlertPayload.targetBytes` |
| Trace route length | 3000 characters | `PushAlertPayload.maxTraceCharacters` |
| Alert body length | 178 characters | `PushAlertPayload.maxBodyLength` |

### Privacy of an alert

- The alert goes to APNs over TLS. The payload is not end-to-end encrypted.
- It carries the trigger, the time, the time zone and the name of the Mac. The Mac name can contain a person's name.
- It carries the coordinates, the IP address and the trace route if the record has them.
- It carries the name and the kind of the capture file, never the image. The companion finds the photo in iCloud by this name.
- The companion accepts any payload on its topic. The pairing carries no secret yet.

## Topics

### Sending

- ``PushNotifier``
- ``PushOutbox``
- ``APNsClient``
- ``APNsTransport``
- ``APNsResponse``
- ``APNsError``
- ``NetworkReachability``

### Pairing

- ``PairingPayload``
- ``PairingPayloadError``
- ``APNsEnvironment``
- ``PairedDevice``
- ``PairingStatus``
- ``PushPairingViewModel``
- ``CompanionPromptManager``

### Payload

- ``PushAlertPayload``
- ``PushAlertPayloadError``
