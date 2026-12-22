# Settings

Find each stored option, its default and its page in the settings window.

## Overview

``AppSettings`` stores each group as one value in the user defaults. Code depends on ``AppSettingsProtocol``, so tests and previews can use an in-memory type.

| Page | Group | Controls |
|---|---|---|
| Capture | ``SnapshotSettings`` | Photo or video, length, size, quality |
| Triggers | ``TriggerSettings`` | One switch per trigger and the locked-input delay |
| Options | ``OptionsSettings`` | History length, location, IP address, trace route |
| Sync | ``SyncSettings``, ``RetentionSettings`` | iCloud, Dropbox, copies on disk, file retention |
| Notifications | ``SyncSettings`` | Local notification, iPhone push and, in the direct build, Mail |
| Security | ``OptionsSettings``, ``AuthSettings`` | Password and biometric protection |

``UISettings`` holds interface state, such as the last open page.

### Defaults that matter

- Wake-up and login are the only triggers that are on after installation.
- Every output channel is off.
- Location, IP address and trace route are off.
- Protection is off.

### Change a stored group

A decoding error resets the whole group to its defaults. If you add a key to a group that shipped before, decode it with a fallback, as ``TriggerSettings`` and ``SyncSettings`` do. Otherwise an update removes the owner's choices.

``AppSettings/resetToDefaults()`` resets every group. It keeps the retention start date, so the upgrade notice does not appear again.

## Topics

### Store

- ``AppSettingsProtocol``
- ``AppSettings``

### Groups

- ``OptionsSettings``
- ``AuthSettings``
- ``SyncSettings``
- ``UISettings``

### Interface

- ``SettingsPage``
- ``SettingsView``
- ``SettingsViewModel``
