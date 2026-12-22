# Getting Started

Build, run and test the macOS app.

## Overview

You need Xcode 27 or later, Swift 6.4 and a Mac with macOS 15.0 or later. A camera is necessary to test real captures.

1. Clone the repository and open `Lock-Watcher.xcodeproj`.
2. Provide `Source/Application/Secrets.swift`. Git ignores this file. `ci_scripts/ci_post_clone.sh` shows every constant that it must declare. Empty APNs values are valid and turn off the embedded push key.
3. Select a scheme and press Command-R.

### Choose a scheme

| Scheme | Distribution | Differences |
|---|---|---|
| `Lock-Watcher` | Mac App Store | No wrong-password trigger and no Mail channel |
| `Lock-Watcher-non-mas` | Direct | Adds ``WrongPasswordListener`` and ``MailNotifier``, with their XPC services |
| `Lock-Watcher-Companion` | iOS | The iPhone app; see its own catalog |

The direct build sets the `NON_MAS_CONFIG` compilation condition. Shared code reads the result from ``AppSettings/isMASBuild``:

```swift
let listener: BaseListenerProtocol? = AppSettings.isMASBuild ? nil : WrongPasswordListener()
```

### Build from the command line

```bash
# Mac App Store build
xcodebuild -project Lock-Watcher.xcodeproj -scheme Lock-Watcher -configuration Release build

# Direct distribution build
xcodebuild -project Lock-Watcher.xcodeproj -scheme Lock-Watcher-non-mas -configuration Release build
```

### Run the tests

```bash
# All tests of the scheme
xcodebuild test -project Lock-Watcher.xcodeproj -scheme Lock-Watcher -destination 'platform=macOS'

# UI tests only
xcodebuild test -project Lock-Watcher.xcodeproj -scheme Lock-Watcher -destination 'platform=macOS' \
  -only-testing:Lock-WatcherUITests

# Push notifier tests only
xcodebuild test -project Lock-Watcher.xcodeproj -scheme Lock-Watcher -destination 'platform=macOS' \
  -only-testing:Lock-WatcherTests/PushNotifierTest
```

### Build this documentation

In Xcode, choose Product > Build Documentation, or run:

```bash
xcodebuild docbuild -project Lock-Watcher.xcodeproj -scheme Lock-Watcher -destination 'platform=macOS'
```

### Format the code

Run `swiftformat .` before you commit. The rules are in `.swiftformat`.

### Reset the permissions

macOS remembers each camera, location and notification answer. To see the prompts again, reset them:

```bash
tccutil reset All com.igrsoft.Lock-Watcher
```

## See Also

- <doc:Architecture>
- <doc:DebugLaunchVariables>
