# Alert Detail

Show everything that one alert carries.

## Overview

``AlertDetailView`` is part of Pro. A free account sees a lock on each row, and a tap opens the Pro tab.

| Card | Content | Shown when |
|---|---|---|
| Header | Trigger and Mac name | Always; the name only if the alert has it |
| When | Time on the iPhone, and on the Mac if its time zone differs | Always |
| Where | Map, coordinates, Open in Maps, Copy | Always; a short message replaces the map if there is no location |
| Network | IP address and trace route | The alert has at least one of them |
| Capture | The photo, or a note that a video was recorded | The alert names a capture |

The Mac leaves out the location, the IP address and the trace route when their options are off.

### Match the photo

An alert carries only a file name. The card looks for a photo with the same name in ``CloudPhotoLibrary``. An alert can arrive before iCloud lists the file. The card then refreshes the list once when it opens and offers a retry button.

A photo appears only if iCloud sync is on in the Mac app and both devices use the same iCloud account. Videos stay in iCloud Drive; the companion does not play them.

### Share an alert

The share button sends plain text: the alert, the Mac name, the time, the coordinates with an Apple Maps link, and the IP address. It leaves out the trace route and the photo. ``AlertFormat`` creates this text.

> Note: The map loads tiles from Apple Maps, so Apple receives a request for that area.

## Topics

### Interface

- ``AlertDetailView``

### Formatting

- ``AlertFormat``
