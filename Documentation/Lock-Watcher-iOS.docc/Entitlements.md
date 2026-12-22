# Entitlements

See why each capability of the companion exists.

## Overview

The entitlements are in `Companion/Resources/Companion.entitlements`. Each one has a single reason.

| Entitlement | Reason |
|---|---|
| `aps-environment` | Registers for APNs in the environment that the build configuration sets |
| `com.apple.developer.icloud-container-identifiers` | Names the container `iCloud.com.igrsoft.lockwatcher` that the Photos tab reads |
| `com.apple.developer.icloud-services` | Enables iCloud Documents for that container |
| `com.apple.developer.ubiquity-container-identifiers` | Lets the iCloud Documents API find the container |
| `com.apple.developer.usernotifications.time-sensitive` | Lets an alert use the time-sensitive level that its payload requests |

To compare this table with the file, list its keys:

```bash
grep -o '<key>[^<]*</key>' Companion/Resources/Companion.entitlements
```

### One bundle ID for two apps

The companion uses the bundle ID of the Mac App Store app, `com.igrsoft.Lock-Watcher`. This is by design:

- Universal purchase needs one bundle ID.
- Both apps use the same iCloud container.
- The bundle ID is also the APNs topic that the Mac expects in a pairing code.

`COMPANION_BUNDLE_ID` in `Configurations/base.xcconfig` sets the value for both apps.
