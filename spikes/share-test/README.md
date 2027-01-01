# Test A: what does a shop's Share button give us?

Throwaway test app. It is not part of the product and will be deleted once the results are written down.

**Question:** when you tap Share on a product in a shop app, do we get a link, a product name or a price? The answer decides how much the app can fill in for you when you hold something.

## Run it on your iPhone

A free Apple ID is enough. The paid developer account is not needed for this test.

1. Open `ShareTest.xcodeproj` in Xcode and connect your iPhone.
2. Select the **ShareTest** target, open **Signing & Capabilities** and choose your personal team. Do the same for the **Share** target.
3. If Xcode says the identifier is taken, change `cartnap.spike.sharetest` to something of your own. The Share target must start with the same text and end in `.share`.
4. Press Run. If iOS blocks the app, allow it under Settings > General > VPN & Device Management.
5. In each shop app, open any product and tap **Share > Share test**. If it is not listed, tap **More** and turn it on.
6. Tap **Copy** and paste the result into a note.

Do not commit the team ID that Xcode adds to the project. This repository is public.

## Results

| App | Share test listed? | Link | Name in the text | Price in the text | Title read from the link |
|---|---|---|---|---|---|
| Amazon India | | | | | |
| Flipkart | | | | | |
| Myntra | | | | | |
| Blinkit | | | | | |
| Instagram ad or shop post | | | | | |

## What we do with each result

| Result | What the app does |
|---|---|
| Link and name | Fill in the name, ask only for the price |
| Link only | Try to read the title from the link, otherwise ask for the name |
| Nothing useful, or not listed | Use the widget or a screenshot for that shop |
