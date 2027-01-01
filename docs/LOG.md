# Project log

Newest entry first. Each entry is committed with the work it describes.

## 1 January 2027: screens approved, Phase 2 planned

**Done**
- Founder approved the ten main screens.
- Wrote the [Phase 2 build plan](superpowers/plans/2027-01-01-phase-2-core.md): 14 tasks, tests first. No app code yet.
- Saved the six goat drawings as [files](design/goat/).

**Learned,** from throwaway checks on the iOS 27.3 simulator
- The share button can write to a folder shared with the app.
- It can set a reminder that arrives while the app is closed, once the app has permission.
- A free Apple account allows that shared folder, so Phase 2 can run on the founder's iPhone without the paid account.
- Muted text on the bright green measures 4.2 for contrast, below the 4.5 minimum. All other text and background pairs pass, in light and dark.

**Proposed change to the design**
- The share button saves one small file per item and the app imports it. The approved design had it write to the database.

**Next**
- Founder reviews the plan and picks how it is built.

## 1 January 2027: name, look and share test

**Done**
- Chose the look, [Goat's world](decisions/0009-look-goats-world.md), from four directions based on real apps.
- Chose the name, [Cartnap](decisions/0010-name-cartnap.md).
- Designed ten main screens, six goat moods, two widgets, a lock screen notification, a dark theme for five screens and an app icon idea. See [main screens](design/main-screens.png) and [icon](design/app-icon-idea.png).
- Built a [throwaway share test app](../spikes/share-test/README.md). On the iOS 27.3 simulator it appears in the share sheet and receives the text and link from a sample.

**Learned**
- Some fonts have no ₹ sign. Baloo 2, the font we chose, has it.
- Reading a title from a link works for a page that exists. When the first sample link pointed to a missing page, the read failed, so the app must always let you type the name.

**Not tested yet**
- Real shop apps. They need an iPhone: see the steps in the share test.
- The pause screen button. It needs the paid Apple Developer account: see [shield test](../spikes/shield-test.md). It does not hold up Phases 2 and 3.
- Largest text size, and contrast measured with a tool.
- Trademark registers for the name.

**Design notes**
- Inter stands in for the iPhone system font in the designs. The app itself will use the system font.
- Text about shop tricks on the "Spot the trick" screen is sample copy and needs a source check before it ships.

**Next**
- Founder approves the ten screens, then the Phase 2 build plan is written.

## 1 January 2027: research and plan

**Done**
- Researched the psychology of impulse buying, methods that help, Duolingo-style hooks, competitors, iOS limits and India as a market. See [research](research/).
- Founder answered the product questions. Choices are in [decisions](decisions/).
- Design approved: [impulse pause design](superpowers/specs/2027-01-01-impulse-pause-design.md).

**Learned**
- A short pause with a clear way out, then writing about the product, then a wait away from the shop is the best-supported loop. Most evidence measures stated urge, not real spending.
- The market is crowded with about 168 apps, but almost none have users.
- "Nah, I'm OK" is the closest rival in spirit. The first sweep missed it.
- Blocker button can open our app from iOS 26.5. Needs a real iPhone test.

**Corrected**
- First draft assumed South Africa as the market. It is India.
- "Nah" was reported as a free name. It is not.

**Next**
- Phase 1: name, character, key screens and two technical tests. No app screens are coded until the designs are approved.
