# Checks that need a real iPhone

The simulator cannot answer these. A free Apple ID is enough for all of them.

## Put Cartnap on your iPhone

1. Create the file `Config/Local.xcconfig` with one line: `DEVELOPMENT_TEAM = ` followed by your team ID. Git ignores this file. To find the ID, open Xcode > Settings > Accounts, select your Apple ID and then your personal team.
2. Open `Cartnap.xcodeproj`, connect your iPhone and choose it at the top of the window.
3. Press Run. If iOS blocks the app, allow it under Settings > General > VPN & Device Management. If Xcode asks for Developer Mode, turn it on under Settings > Privacy & Security.

The iPhone needs iOS 26.5 or newer. With a free Apple ID you can have three apps from Xcode at a time, and each stops opening after 7 days. Press Run again to renew it. Your items stay.

Do not choose a team inside Xcode's Signing tab. That writes your team ID into a file this public repository tracks.

## Phase 2 checks

| Check | Passes when | Result |
|---|---|---|
| Photograph a price tag in a physical store and hold it | It is in Today with its photo | |
| Hold something, close Cartnap and wait for the reminder | It arrives and names nothing | |
| Share a photo taken at the camera's highest resolution | The share sheet stays open and the photo is in Today | |
| Add a photo that is only in iCloud, then finish straight away | The photo appears in Today a little later | |
| Share the same Amazon product from two different searches | Today lists it once | |
| Airplane mode | Adding and holding still work | |
| First launch, measured in Instruments | First frame in under 400 ms | **Pass,** 1 January 2027. iPhone 13 Pro, iOS 27.3.1, release build: 228 ms the first time, then 304 and 160 ms. |

## Learn tab checks

| Check | Passes when | Result |
|---|---|---|
| Read an article in airplane mode | The whole article shows | |
| Tap "Call 14416", then cancel Apple's question | The question names 14416, and cancelling returns you to Cartnap. Nobody is called. Note whether "The call didn’t start" appears | |
| Turn on VoiceOver and move to "Call 14416" | It reads five digits, not "fourteen thousand" | |
| Open an OCD article, go to the home screen, come back after six minutes | Cartnap is on Today | |
| Launch again, measured in Instruments | First frame still in under 400 ms | **Pass,** 1 January 2027. Same iPhone, release build: 166 and 167 ms. A third recording failed |

## What shops hand over

Open a product in each app, then Share > Cartnap. If Cartnap is not listed, tap More and turn it on. Note what it filled in.

| App | Cartnap listed? | Name right? | Price right? |
|---|---|---|---|
| Amazon India | | | |
| Flipkart | | | |
| Myntra | | | |
| Blinkit | | | |
| Instagram ad or shop post | | | |

When a name or price is wrong, run the [share test app](../spikes/share-test/README.md) on the same product to see the exact text. Each fix gets a test sample with a made-up product name.
