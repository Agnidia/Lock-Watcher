# Debug Launch Variables

Show interface states without real captures, iCloud or a paired iPhone.

## Overview

Debug builds of the Mac app read two environment variables. Release builds do not contain this code. Set the variables in the scheme, under Run > Arguments > Environment Variables.

| Variable | Values | Effect |
|---|---|---|
| `LW_PREVIEW` | `1`, `true`, `yes`, `on` | Fills the popover history with preview persons and shows a paired iPhone in Settings > Notifications |
| `LW_PUSH_FIXTURE` | `unpaired`, `paired`, `needsRepair`, `cameraDenied`, `invalidCode` | Shows one state of the push settings; it wins over `LW_PREVIEW` |

With `LW_PREVIEW`, the app does not read or write the real history, so it does not keep live captures there.

`LW_PREVIEW` also works in the companion. The other companion variables are in the "Preview and Fixtures" article of the iOS catalog.
