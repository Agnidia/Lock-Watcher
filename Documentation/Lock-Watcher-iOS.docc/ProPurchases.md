# Pro Purchases

Sell, restore and check the Pro upgrade.

## Overview

Pro adds the alert detail, the full alert history, and photo zoom and share. ``ProStore`` uses StoreKit through the SKHelper package. Any one of three products unlocks Pro:

| Product | ID |
|---|---|
| Monthly subscription | `com.igrsoft.LockWatcher.pro.month` |
| Yearly subscription, preselected | `com.igrsoft.LockWatcher.pro.year` |
| Lifetime purchase | `com.igrsoft.LockWatcher.pro.lifetime` |

### Resolve the status

``ProStatus`` tells the interface what the user owns. If there is more than one active product, lifetime wins over yearly, and yearly wins over monthly. A cancelled subscription counts until its expiration date.

```swift
let owned = ProEntitlementSnapshot(
    productId: ProProduct.year,
    expirationDate: Date(timeIntervalSinceNow: 86_400),
    willAutoRenew: false
)
let result = ProStatus.resolve([owned], now: .now)
// result.status is .cancelled(expirationDate): Pro is still active for one day
```

### Refresh the status

The status changes outside the app, so ``ProStore`` reads the entitlements at launch, on each activation, after a purchase or restore, and on each StoreKit update. Refreshes can overlap. Only the newest one writes its result.

After a purchase, the store shows Pro at once and does not wait for StoreKit's entitlement list, which can be late.

### Restore

Restore syncs with the App Store and reports restored, not found or failed. If the user cancels the sign-in, it reports nothing. A restore does not turn the renewal of a cancelled subscription on again.

### Test purchases

`Companion/Resources/Companion.storekit` is the StoreKit configuration for local tests. To see Pro without a purchase, use `LW_COMPANION_FORCE_PRO` from <doc:PreviewAndFixtures>.

## Topics

### Store

- ``ProStore``
- ``ProPlan``
- ``ProRestoreResult``

### Entitlement

- ``ProEntitlementProviding``
- ``ProEntitlementSnapshot``
- ``ProStatus``
- ``ProProduct``
- ``ProPricing``

### Interface

- ``ProView``
