# Receiving Alerts

Follow an alert from the notification to the inbox.

## Overview

``NotificationReceiver`` is the notification delegate. It turns each notification into a ``ReceivedAlert`` and gives it to ``AlertInbox``. The app has no notification service extension, so it collects the alerts that arrived while it was closed on the next activation.

> Note: An alert that the user clears from Notification Center before the next activation does not enter the inbox.

### Decode the payload

The Mac encodes a ``PushAlertPayload``. Each key after `date` is optional, so different versions of the two apps work together. If the payload is not valid, the inbox keeps the visible text of the notification.

| Key | Content |
|---|---|
| `trigger` | Raw value of ``AlertTrigger`` |
| `date` | Unix time in seconds |
| `lat`, `lon` | Coordinates |
| `ip` | IP address |
| `trace` | Trace route text, trimmed to fit |
| `file`, `media` | Name of the capture file, and `photo` or `video` |
| `host`, `tz` | Name and time zone of the Mac |

A trigger from a newer Mac can be unknown to this version. The app then shows the alert text and a bell symbol.

The companion accepts any payload on its topic. The pairing carries no secret that proves which Mac sent the alert.

### Keep the inbox

``AlertInbox`` removes duplicates by notification identifier and sorts from newest to oldest.

| Account | Alerts stored | Alerts shown |
|---|---|---|
| Free | Up to 999 | 3 |
| Pro | Up to 999 | All |

Storage does not shrink when Pro ends, so a renewal shows the history again.

```swift
@MainActor
func showInbox() {
    let inbox = AlertInbox(store: InMemoryAlertStore())
    inbox.ingest([
        ReceivedAlert(id: "1", title: "Lock-Watcher", body: "USB connected",
                      trigger: AlertTrigger.usbConnected.rawValue, date: .now,
                      latitude: nil, longitude: nil, ip: nil)
    ])
    print(inbox.visibleAlerts(isPro: false).count) // 1
}
```

### Protect the history

Alerts contain locations and IP addresses. ``FileAlertStore`` writes them with complete file protection, so the file is not readable while the iPhone is locked.

The system can start the app during a lock. If the history exists but is not readable, the inbox does not save until a later read succeeds. A failed load therefore never overwrites the stored history.

## Topics

### Reception

- ``NotificationReceiver``
- ``PushAlertPayload``
- ``PushAlertPayloadError``
- ``ReceivedAlert``
- ``AlertTrigger``

### Storage

- ``AlertInbox``
- ``AlertPersisting``
- ``FileAlertStore``
- ``InMemoryAlertStore``

### Interface

- ``AlertsView``
- ``AlertRow``
