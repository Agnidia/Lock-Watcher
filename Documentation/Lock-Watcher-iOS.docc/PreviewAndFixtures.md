# Preview and Fixtures

Open any screen with preview data for development and screenshots.

## Overview

A Debug build can replace the live inbox, the iCloud photos and StoreKit with preview data. Launch variables select the data. Release builds do not contain this code.

`LW_PREVIEW=1` is the quickest start. It turns Pro on, adds one alert per trigger and shows the 11 preview persons as photos. The same variable works in the Mac app.

Set the variables in the scheme, under Run > Arguments > Environment Variables. For a simulator, add the `SIMCTL_CHILD_` prefix:

```bash
SIMCTL_CHILD_LW_COMPANION_PRO=1 \
SIMCTL_CHILD_LW_COMPANION_TRIGGERS=lockedInput,onWakeUp \
SIMCTL_CHILD_LW_COMPANION_ALERT_COUNT=5 \
  xcrun simctl launch booted com.igrsoft.Lock-Watcher
```

### Variables

`LW_COMPANION_FIXTURE` sets the base state. Each other variable changes one part of it.

| Variable | Values | Effect |
|---|---|---|
| `LW_PREVIEW` | `1`, `true`, `yes`, `on` | Preview data everywhere; a preset in `LW_COMPANION_FIXTURE` replaces it |
| `LW_COMPANION_FIXTURE` | A preset from the next table | Base state |
| `LW_COMPANION_PRO` | `1`, `0` | Pro on or off |
| `LW_COMPANION_TAB` | `alerts`, `photos`, `pair`, `pro` | Tab at launch |
| `LW_COMPANION_TRIGGERS` | `all`, `none`, or trigger names separated by commas | Alerts in the inbox |
| `LW_COMPANION_ALERT_COUNT` | A number | Number of alerts; the triggers repeat if necessary |
| `LW_COMPANION_OPEN_ALERT` | A trigger name | Opens the detail of that alert |
| `LW_COMPANION_SCROLL_BOTTOM` | `1` | Scrolls the open detail to its last card |
| `LW_COMPANION_PHOTOS` | `all`, `none`, `unavailable`, or a number | Photo grid; the persons repeat above 11 |
| `LW_COMPANION_OPEN_PHOTO` | A photo index from 0 | Opens that photo |
| `LW_COMPANION_PUSH` | `ready`, `denied` | Notification permission and QR code |
| `LW_COMPANION_PLANS` | `1` | Shows three invented Pro plans |
| `LW_COMPANION_FORCE_PRO` | `1` | Keeps the live alerts and photos and only unlocks Pro |

### Presets

| Preset | Shows |
|---|---|
| `ready`, `denied`, `pair` | Empty inbox with a token, refused notifications, the Pair tab |
| `alerts`, `alertsMany`, `triggers` | A free inbox with 2 alerts, 15 alerts, or one alert per trigger |
| `pro`, `proTriggers` | A Pro inbox with 15 alerts, or one alert per trigger |
| `detail.<trigger>`, `detail.<trigger>.bottom` | The detail of one trigger, from the top or the bottom |
| `proDetailBare` | A detail with only the fields that are always present |
| `photos`, `proPhotos`, `photoDetail`, `photosUnavailable` | Photos tab states |
| `proOffers` | The Pro tab of a free account with three invented plans |

### Trigger names

The names are the raw values of ``AlertTrigger``: `setup`, `onWakeUp`, `onWrongPassword`, `onBatteryPower`, `onACPower`, `usbConnected`, `logedIn`, `displayAttached`, `locationChanged`, `lockedInput` and `debug`.

> Important: `logedIn` is the spelling in the payload contract. Do not correct it, because older versions of the apps depend on it.
