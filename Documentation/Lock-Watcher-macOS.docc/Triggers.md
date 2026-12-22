# Triggers

Learn which events start a capture, and what each listener ignores.

## Overview

A trigger is an event that can start a capture. Each one has a listener that conforms to ``BaseListenerProtocol`` and a switch in ``TriggerSettings``. ``TriggerManager`` starts only the listeners that are on.

| Trigger | Listener | Fires when | Default |
|---|---|---|---|
| Wake-up | ``WakeUpListener`` | The screens wake | On |
| Login | ``LoginListener`` | The session unlocks after a lock | On |
| Battery power | ``PowerListener`` | The Mac changes from AC to battery | Off |
| USB mount | ``USBListener`` | A removable or external drive mounts | Off |
| Display attach | ``DisplayListener`` | A new display appears while locked | Off |
| Location change | ``GeofenceListener`` | The Mac moves the set distance (1–200 m) while locked | Off |
| Locked input | ``LockedInputListener`` | A key press or mouse click while locked | Off |
| Wrong password | ``WrongPasswordListener`` | The system log shows a failed login; direct build only | Off |

### Triggers that need a locked session

``MacOSLockDetector`` publishes the lock state once per second. ``LockGraceGate`` turns these ticks into lock periods for the display, location and locked-input listeners.

- Only a change from unlocked to locked arms the gate. A listener that starts during a lock stays silent until the next lock.
- An armed period fires at most once.
- An unlock before the grace time ends cancels the pending capture.

This example shows a gate with a 10-second grace time:

```swift
var gate = LockGraceGate(grace: 10)
let start = Date()

_ = gate.tick(isLocked: false, now: start)                              // .didUnlock
_ = gate.tick(isLocked: true, now: start.addingTimeInterval(1))         // .didLock
gate.propose(at: start.addingTimeInterval(2))
_ = gate.tick(isLocked: true, now: start.addingTimeInterval(12))        // .fire
```

### Display attach

The listener records the online displays when the lock starts and compares them on each tick. Resolution changes and wake reconfiguration do not count. The lock must hold for 10 seconds after a new display appears.

### Location change

The owner sets the distance in Settings, from 1 to 200 m. The default is 25 m. Short distances can detect a move to another room, but position jitter on Wi-Fi can also cause false captures.

``GeofenceRule`` sets the other limits:

- The baseline is the average of the positions from the last 60 seconds before the lock. More accurate positions have more weight.
- Two positions in a row must be at the set distance or farther. One position alone does not start a capture.
- The app ignores a position that is less accurate than 100 m or older than 120 seconds. Where macOS reports only such positions, the trigger stays silent.

The listener uses standard location updates, because significant-change monitoring ignores a distance setting.

This trigger needs location access. If the owner removes the access, ``TriggerManager`` turns the setting off.

### Locked input

The listener reads the time since the last key press or mouse click. It never sees which key was pressed, so it needs no Accessibility or Input Monitoring permission. Mouse movement and scrolling do not count.

- Input in the first 5 seconds of a lock is ignored.
- The lock must then hold for the delay that the owner sets, from 0 to 10 seconds. The default is 10.
- After a capture, the listener waits 30 seconds and arms itself again.

### USB mount

``VolumeClassifier`` decides what counts. Disk images, network shares and internal volumes are ignored. If the app cannot read the facts of a volume, it treats the volume as external and fires.

### Add a trigger

1. Add a case to ``ListenerName`` and to ``AlertTrigger``. The companion uses the raw value of ``AlertTrigger``, so do not rename an existing case.
2. Write a listener that conforms to ``BaseListenerProtocol``.
3. Return it from the default listener factory in ``TriggerManager``.
4. Add a switch to ``TriggerSettings`` and start the listener in ``TriggerManager``.
5. Add the localized `TriggerType_<raw value>` name, and the companion's name and symbol.

## Topics

### Coordination

- ``TriggerManagerProtocol``
- ``TriggerSettings``
- ``AlertTrigger``
- ``TriggerType``

### Listener contract

- ``BaseListenerProtocol``
- ``ListenerName``
- ``ListenerEvent``

### Listeners

- ``WakeUpListener``
- ``LoginListener``
- ``PowerListener``
- ``USBListener``
- ``DisplayListener``
- ``GeofenceListener``
- ``LockedInputListener``
- ``WrongPasswordListener``

### Lock state

- ``MacOSLockDetectorProtocol``
- ``MacOSLockDetector``
- ``LockGraceGate``

### Classification rules

- ``GeofenceRule``
- ``LocationMonitoring``
- ``VolumeClass``
- ``VolumeClassifier``
- ``VolumeFacts``
