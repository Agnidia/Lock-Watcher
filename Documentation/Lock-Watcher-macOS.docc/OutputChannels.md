# Output Channels

Send each record to the places that the owner chose.

## Overview

A channel is a type that conforms to ``NotifierProtocol``. ``NotificationManager`` runs all enabled channels at the same time. One failed channel does not stop the others.

| Channel | Type | Sends | Success means |
|---|---|---|---|
| iCloud | ``ICloudNotifier`` | Movie, and the still with its details drawn on it | Confirmed |
| Dropbox | ``DropboxNotifier`` | Movie, and the still with its details drawn on it | Confirmed |
| Mail | ``MailNotifier`` | One attachment, through the Mail app; direct build only | Unconfirmed |
| Local notification | ``NotificationNotifier`` | Trigger name and one attachment | Confirmed |
| iPhone push | ``PushNotifier`` | An alert with details, no image | Unconfirmed |

All channels are off by default.

### Read the delivery report

``DeliveryReport`` keeps one ``DeliveryOutcome`` per channel that ran. The retention rule "None (remove after upload)" depends on it:

```swift
let report = DeliveryReport(outcomes: [.iCloud: .confirmed, .push: .unconfirmed])
report.isRemoteUploadConfirmed // true

let withMail = DeliveryReport(outcomes: [.iCloud: .confirmed, .mail: .unconfirmed])
withMail.isRemoteUploadConfirmed // false: Mail must still be able to read its attachment
```

For iCloud, confirmed means that the file is in the iCloud folder on this Mac. The system uploads it later.

### Attachment limits

``MediaAttachmentPolicy`` selects the file for the channels with a size limit. Mail accepts a movie up to 20 MB and a local notification accepts one up to 50 MB. A larger movie is replaced by its poster.

### Add a channel

1. Write a type that conforms to ``NotifierProtocol`` and throws ``NotifierError`` on failure.
2. Add a case to ``NotifierChannel``.
3. Add a switch to ``SyncSettings`` and start the channel in ``NotificationManager``.
4. Report ``DeliveryOutcome/confirmed`` only when the app knows that the copy exists.

Do not write file paths, tokens or locations to the log.

## Topics

### Orchestration

- ``NotificationManagerProtocol``
- ``NotifierChannel``
- ``DeliveryOutcome``
- ``DeliveryReport``

### Channel contract

- ``NotifierProtocol``
- ``NotifierError``
- ``MediaAttachmentPolicy``

### Channels

- ``ICloudNotifier``
- ``DropboxNotifier``
- ``DropboxNotifierProtocol``
- ``MailNotifier``
- ``NotificationNotifier``
- ``PushNotifier``

### Shared iCloud contract

- ``CloudCaptureContract``
