# APNs Key Management

Configure, protect and rotate the keys that sign push alerts.

## Overview

The Mac binary embeds one `.p8` key per APNs environment. CI writes both keys into `Source/Application/Secrets.swift`, which Git ignores.

> Warning: Anyone who extracts the embedded key can send alerts to this topic. The owner accepted this risk in the security review of the feature. Apple's APNs keys can be valid for a whole team, so the owner also attests that these keys are used only for APNs and only for the companion topic.

### Which key signs an alert

``APNsCredentialsProvider`` uses the first match:

1. The owner's own key, if one is saved. It applies to both environments.
2. The embedded key for the environment of the paired iPhone.
3. No key: the send fails with `missingConfiguration`.

The sandbox key compiles only under `#if DEBUG`. A Release build has an empty sandbox key and fails closed.

### CI secrets

`ci_scripts/ci_post_clone.sh` reads these Xcode Cloud secrets:

| Secret | Content |
|---|---|
| `SECRETS_APNS_TEAM_ID` | Team ID of the embedded keys |
| `SECRETS_APNS_SANDBOX_KEY_ID`, `SECRETS_APNS_SANDBOX_KEY_P8_BASE64` | Sandbox key, for Debug builds; blanked for archive builds |
| `SECRETS_APNS_PRODUCTION_KEY_ID`, `SECRETS_APNS_PRODUCTION_KEY_P8_BASE64` | Production key |

TestFlight and App Store builds therefore carry the production key only.

No `.p8` file belongs in the repository. This command must print nothing:

```bash
git ls-files '*.p8'
```

### Set up the Apple portal

1. In Certificates, Identifiers & Profiles, open the App ID `com.igrsoft.Lock-Watcher`. Enable Push Notifications, Time Sensitive Notifications and iCloud Documents. Add the container `iCloud.com.igrsoft.lockwatcher`.
2. In App Store Connect, add an iOS platform to the existing Lock-Watcher record with the same bundle ID. This enables universal purchase.
3. Under Keys, create an APNs key. Save its Key ID, the Team ID and the base64 text of the `.p8` file as the secrets above. Never commit the file, and never paste it into a chat or an issue.
4. Archive in Xcode Cloud and distribute through TestFlight. Archives register for production only.

### Rotate the key

1. Create a new APNs key and record its Key ID.
2. In Xcode Cloud, replace the two production secrets. Replace the sandbox pair too if Debug builds use the new key.
3. Ship a Release build of the Mac app with the new key.
4. Confirm that the owner runs the new build.
5. Revoke the old key in the Apple Developer portal.

A build with a revoked key gets a 403 from APNs, which the app reports as `rejected(403, reason)`. The app does not ask the user to update in this case.

### Use a Release Mac with a development companion

An iPhone app that you run from Xcode registers for the sandbox environment. A Release Mac has no sandbox key, so its alerts fail with `missingConfiguration`. Do one of these:

- Save an own key on the Mac.
- Pair a TestFlight or App Store build, which registers for production.

## Topics

### Resolution

- ``APNsCredentialsProviding``
- ``APNsCredentialsProvider``
- ``APNsProviderCredentials``
- ``EmbeddedAPNsKey``

### Keychain storage

- ``APNsCredentialStoring``
- ``APNsCredentialStore``
- ``BYOKCredentials``
