# Capture Pipeline

See how a trigger becomes a photo or a video record.

## Overview

``ThiefManager`` owns the camera through ``CameraCapturing``. The production type, ``CameraSnapCamera``, wraps the CameraSnap library. Before each capture it selects the first camera that the system reports, so a camera that was attached later is available.

### Photo or video

``SnapshotSettings`` controls the output:

| Setting | Values | Default |
|---|---|---|
| Type | Photo or video | Photo |
| Video length | 1–5 seconds | 3 seconds |
| Size | Original, 1/2, 1/4 | Original |
| JPEG quality | Low 25, Medium 50, High 75, Original 100 | High |

Video has no sound. The app has no microphone entitlement. The JPEG quality setting applies to photos only.

A video record also has a still image, the poster. ``AVPosterFrameExtractor`` takes it from the middle of the movie. If a recording fails for any reason, the app takes a photo instead.

### Triggers that arrive together

One trigger uses the camera at a time. If a second trigger arrives during a capture, the app queues one photo. More triggers in the same busy period join that queued photo and create no record of their own.

### Denied camera access

If camera access is denied, no trigger captures. The app posts one local notification per launch. It does not open a window, because the person at the Mac could see it.

### What a record contains

``ThiefDto`` holds the result of one trigger:

| Field | Present when |
|---|---|
| Date and trigger type | Always |
| Photo, or movie with poster | The camera returned them |
| Coordinates | "Add location info to snapshot" is on and a position is known |
| IP address | "Add IP Address info to snapshot" is on |
| Trace route | The trace route option is on and has a server |

The app asks `api.ipify.org` for the public IP address. A trace route stops after 16 hops.

> Important: Both options contact servers on the internet. They are off by default.

The app writes the files to a `Lock-Watcher` folder in the Documents folder. In the sandbox, that is the Documents folder of the app container.

## Topics

### Camera

- ``CameraCapturing``
- ``CameraSnapCamera``
- ``CaptureConfiguration``
- ``CameraAccessNoticePresenting``

### Output

- ``SnapshotSettings``
- ``SnapshotQuality``
- ``CaptureOutputType``
- ``CaptureMedia``
- ``PosterFrameExtracting``
- ``AVPosterFrameExtractor``

### Record

- ``ThiefDto``

### Supporting utilities

- ``FileSystemUtilProtocol``
- ``NetworkUtilProtocol``
- ``PermissionsUtils``
