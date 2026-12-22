# Architecture

Follow one event from the listener to the delivered record.

## Overview

The app uses MVVM with a coordinator for the interface. Managers hold the business logic, listeners detect events, and notifiers deliver records. Collaborators arrive through initializers, so tests can replace them.

```
MainApp ── AppDelegate ── AppDelegateModel
                              │
             ┌────────────────┴───────────────┐
             ▼                                ▼
      MainCoordinator                   ThiefManager
   (popover, first launch)                    │
                                              │ starts
                                              ▼
     listeners ── AsyncStream ──▶ TriggerManager
                                              │ TriggerType
                                              ▼
                                  ThiefManager: capture
                                              │ ThiefDto
               ┌──────────────────────────────┤
               ▼                              ▼
     NotificationManager              DatabaseManager
   (iCloud, Dropbox, Mail,                    │
     notification, push)                      ▼
               └── DeliveryReport ──▶ RetentionManager
```

### Startup

``AppDelegateModel`` is the composition root. It creates the settings, ``ThiefManager``, ``MainCoordinator`` and the status bar item. It hides the Dock icon and shows the first-launch window once. If the owner opened the app from a capture notification, it opens that capture.

### From an event to a record

1. ``TriggerManager`` starts one listener for each enabled trigger and reads its `AsyncStream`.
2. A listener yields a ``ListenerEvent``. The manager passes the trigger to ``ThiefManager``.
3. ``ThiefManager`` captures through ``CameraCapturing`` and builds a ``ThiefDto``.
4. ``NotificationManager`` sends the record through every enabled channel at the same time and returns a ``DeliveryReport``.
5. ``DatabaseManager`` adds the record to the history.
6. ``RetentionManager`` uses the report to decide which local files it can delete.

Delivery comes before storage. A slow channel therefore delays the moment when the record appears in the popover.

### Concurrency

The project uses Swift 6 strict concurrency.

| Isolation | Types | Reason |
|---|---|---|
| Main actor | Coordinator, view models, listeners, ``TriggerManager``, ``ThiefManager`` | They use AppKit, Core Location and notification delegates |
| Actor | ``APNsClient``, ``PushOutbox``, ``RetentionPruner`` | They own mutable state or do blocking file work |
| Sendable | ``ThiefDto``, ``DeliveryReport``, ``PushNotifier`` | They cross isolation boundaries |

### XPC services

Each helper runs in its own process, so its entitlements stay out of the main app.

| Service | Builds | Role |
|---|---|---|
| `XPCPower` | Both | Reports changes between battery and AC power to ``PowerListener`` |
| `XPCAuthentication` | Direct only | Searches the system log for failed logins for ``WrongPasswordListener`` |
| `XPCMail` | Direct only | Creates and sends a message in the Mail app for ``MailNotifier`` |

## Topics

### Application

- ``MainApp``
- ``AppDelegate``
- ``AppDelegateModel``
- ``AppDelegateModelProtocol``

### Navigation

- ``BaseCoordinatorProtocol``
- ``MainCoordinator``

### Composition

- ``ThiefManagerProtocol``
- ``ThiefManagerDependencies``
- ``LaunchEnvironment``

### Logging

- ``LogProtocol``
- ``Log``
