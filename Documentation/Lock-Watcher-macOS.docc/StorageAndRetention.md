# Storage and Retention

Know what stays on the Mac, where, and for how long.

## Overview

The app keeps two kinds of local data.

| Data | Location | Limit |
|---|---|---|
| History shown in the popover | `Thiefs` folder in Application Support, written with EasyStash | The last 10 records by default, 1–30 in Settings |
| Capture files | `Lock-Watcher` folder in Documents | The "Keep files" period |

"Save snapshot to disk" makes an extra copy of each photo in the CameraSnap folder. The retention rule also applies to these copies.

> Important: The history is a JSON file that contains the image data. The app does not encrypt it. It relies on the app sandbox and on FileVault. The password in <doc:SecurityAndPrivacy> protects the popover, not the file.

A record without a still image does not enter the history.

### Keep files

``RetentionPeriod`` sets the maximum age of a capture file:

| Option | Files are deleted |
|---|---|
| 1 year | After 365 days |
| 1 month | After 30 days |
| 1 week (default) | After 7 days |
| None (remove after upload) | When every enabled iCloud and Dropbox upload is confirmed and Mail did not run; otherwise after 7 days |

``RetentionManager`` applies the rule at launch, after each record and when the setting changes. Copies in iCloud and Dropbox, sent mail and the images in the history are not deleted.

Files from before the first launch of a version with retention age from that launch, not from their capture date. The app shows one notice before it deletes such files.

### How the pruner stays safe

``RetentionPruner`` deletes files, so it accepts only a small set of targets:

- It works at the top level of fixed folders inside the app's home folder.
- It refuses a folder inside the iCloud container.
- It never follows a symbolic link and never enters a subfolder.
- It ignores hidden files, except recordings that a crash left behind. It deletes those after 24 hours.

## Topics

### History

- ``DatabaseManagerProtocol``
- ``DatabaseManager``
- ``DatabaseDto``
- ``DatabaseDtoList``

### Retention

- ``RetentionManaging``
- ``RetentionManager``
- ``RetentionPeriod``
- ``RetentionSettings``
- ``RetentionNoticePresenting``

### Deletion

- ``RetentionPruning``
- ``RetentionPruner``
- ``RetentionPolicy``
- ``RetentionRoot``
- ``RetentionReport``
