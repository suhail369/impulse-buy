# Test B: can the pause screen's button open our app?

**Status:** waiting. It needs the paid Apple Developer account ($99 a year) and a real iPhone. It does not hold up Phases 2 and 3.

**Question:** when our pause screen covers a shop app, does its button open Cartnap so you can reflect there? Apple added this in iOS 26.5. The installed iOS 27.3 SDK lists it, but nothing here proves it works for an adult's own phone.

## Steps once the account exists

1. Request the Family Controls entitlement for the app and each extension. Apple gives no approval time.
2. Build a throwaway app with one shield extension and one button that returns `openParentalControlsApp`.
3. Approve Screen Time access on the iPhone as an individual, not as a child account.
4. Shield one shop app, open it and tap the button.

## Result

| Check | Result |
|---|---|
| Permission works for an individual | |
| Button opens our app | |
| Our app can tell which shield was tapped | |
| Shield is still there after a restart | |

**If the button fails:** minimum iOS drops to 26.0 and the shield sends a notification that opens the app.
