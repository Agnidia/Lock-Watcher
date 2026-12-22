# Photos Viewer

Read the Mac's captures from iCloud without changing them.

## Overview

The Mac saves captures to the `Documents` folder of the iCloud container `iCloud.com.igrsoft.lockwatcher`. ``ICloudPhotoSource`` reads the same folder. It never writes, renames, moves or deletes a file.

``CloudPhotoLibrary`` owns the list, the loading state and the image cache. Overlapping refreshes share one pass, and a failed refresh keeps the list that is already on screen.

Every account can open the grid and a photo. Zoom and share are part of Pro.

### Which files appear

``CloudCaptureContract`` lists the still formats: JPEG, PNG and HEIC. The grid leaves out videos, hidden files and files above the size limit. It shows the newest photo first.

### Untrusted files

Files from iCloud are untrusted input. ``CloudPhotoImageDecoder`` accepts known still formats only and checks the dimensions before it decodes. On iOS 17.2 or later, the app also turns off every other ImageIO format for the whole process at launch.

| Limit | Value | Source |
|---|---|---|
| File size | 50 MB | `CloudPhotoCatalog.maxFileBytes` |
| Image size | 32,000,000 pixels | `CloudPhotoImageDecoder.maxSourcePixels` |
| Image cache | 120 images, 64 MB | ``CloudPhotoLibrary`` |
| List timeout | 20 s | ``ICloudPhotoSource`` |
| Download timeout | 30 s per photo | ``ICloudPhotoSource`` |

The app checks the size twice: in the iCloud listing before the download, and on disk before the read.

### Use another source

``CloudPhotoSource`` separates the library from iCloud. Tests and previews provide their own source:

```swift
struct EmptyPhotoSource: CloudPhotoSource {
    func listPhotos() async throws -> [CloudPhoto] {
        []
    }

    func imageData(for photo: CloudPhoto) async throws -> Data {
        throw CloudPhotoError.unreadable
    }
}
```

## Topics

### Library

- ``CloudPhotoLibrary``
- ``CloudPhoto``
- ``CloudPhotoCatalog``
- ``CloudPhotoImageState``

### Sources

- ``CloudPhotoSource``
- ``ICloudPhotoSource``
- ``CloudPhotoError``
- ``CloudCaptureContract``

### Decoding

- ``CloudPhotoImageDecoder``

### Interface

- ``PhotosView``
- ``PhotoThumbnail``
- ``PhotoDetailView``
