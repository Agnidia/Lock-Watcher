# Security and Privacy

Understand the permissions, the access protection and the data that leaves the Mac.

## Overview

The app records people and places, so each data flow is a choice of the owner. Every output channel is off after installation. The app has no analytics.

### Permissions

| Permission | Needed for | If denied |
|---|---|---|
| Camera | Captures and the pairing QR code | Triggers capture nothing; one notification per launch |
| Location | Coordinates and the location trigger | Records have no coordinates; the trigger turns off |
| Notifications | Local notifications and app notices | The channel fails; the other channels continue |

### Data that leaves the Mac

| Data | Destination | When |
|---|---|---|
| Captures | The owner's iCloud Drive or Dropbox | The channel is on |
| Captures and location | The mail recipient | Mail is on; direct build only |
| Alert details, no image | Apple's APNs servers | Push is on; see <doc:PushAlerts> |
| A request for the public IP address | `api.ipify.org` | The IP address option is on |
| Trace route packets | The server that the owner enters | The trace route option is on |

### Access protection

``AuthenticationManager`` guards the popover when "Protect access" is on.

> Warning: The code schedules a relock 15 minutes after an unlock, but on a thread without a run loop, so the timer does not fire. Treat the app as unlocked until it quits.

- The app password is stored in the Keychain as a salted SHA-256 hash through ``SecurityUtil``.
- With biometrics allowed, the app asks for Touch ID or Apple Watch. The system prompt also accepts the Mac account password.
- If protection is on but no password is set and biometrics are off, the popover opens without a prompt.

The protection applies to the popover only. The capture files and the history file are not encrypted by the app; see <doc:StorageAndRetention>.

### Secrets

Keys and salts come from `Source/Application/Secrets.swift`, which Git ignores. CI writes this file from its secrets. The pairing and the owner's APNs key are in the Keychain through ``APNsCredentialStore``. They are readable after the first unlock and stay on this device.

### Sandbox and privacy manifest

Both builds use the App Sandbox and the Hardened Runtime. `Resources/PrivacyInfo.xcprivacy` declares two required-reason APIs: file timestamps (`C617.1`) and user defaults (`CA92.1`).

## Topics

### Authentication

- ``AuthenticationManager``
- ``SecurityUtilProtocol``
- ``SecurityUtil``

### Location access

- ``LocationAuthorizationProviding``
- ``LocationAuthorizationService``
