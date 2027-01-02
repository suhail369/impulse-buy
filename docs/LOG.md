# Project log

Newest entry first. Each entry is committed with the work it describes.

## 2 January 2027: Tag Album, the full design

**Asked for**
- The founder picked direction B, Tag Album, and asked for a design document before any code.
- Success moments worth looking forward to, after studying Duolingo, Headspace and Ahead on Mobbin. Interface and motion by Emil Kowalski's design skills and Apple's principles.

**Done**
- [The design document](superpowers/specs/2027-01-02-tag-album-design.md), waiting for approval. The choice of look is [decision 0013](decisions/0013-look-tag-album.md).
- The success moment, as [eight stills](design/tag-moment.png) and as [a page that moves](design/tag-moment.html). Download the page and open it in a browser. It is a throwaway drawing, not app code.

**Changed from the picture of direction B**
- There is no separate success page. The tag you tapped turns over and today's tag is on its back, so nothing opens and nothing has to be closed.

**Learned**
- Headspace ends a session by returning to the same page with the next step marked. Duolingo jokes about what you just did. Google Pay and Swiggy hand out scratch cards, which is the gamble this app refuses.
- Mobbin shows still pictures, so none of our movement is copied from another app.
- Emil's skills are written for websites. The rules about when to animate, springs, order and interruption carry over to iPhone; the browser fixes do not.
- Trying the moving page found two faults that the stills could not show: a fast push threw the tag almost sideways, and the tap after a push could get lost. Both are fixed there and written down as rules.
- A fresh reader went through the document as if they had to build it and found six gaps, such as a waiting tag hiding "I’m tempted" and an item you buy while it naps. All six now have a rule.

## 2 January 2027: three directions for a new look

**Asked for**
- The founder finds the current design not good enough, in both look and liveliness, and wants six habit hooks in the app: a feeling that opens it, an easy main action, a default already picked, rewards that vary, always a next step, and something of your own that builds up.

**Found in the app as it is today**
- It only fits the moment you already want something. Boredom and stress have no way in.
- Holding an item takes four taps after the pause. Every path ends at "Done", the jokes never change, and your saved history is never shown.

**Done**
- New branch, `habit-hooks`. No app code yet.
- Three directions, four screens each, on a new Figma page called "Cartnap – New look". See [the picture](design/three-directions.png).
  - **A. Goat's Hill:** a small world that gains one thing a day.
  - **B. Tag Album:** sale posters turned against the sales, with one new tag a day to keep.
  - **C. Four Feelings:** colour, one question and your own patterns.

**Kept from earlier decisions**
- One reward a day, the same for a quiet day, a pause or a slip. What you get varies. How much you get never does, and it never depends on the number of urges.
- "Always a next step" means one useful step, then a clear end for the day.
- The OCD pages get none of the hooks.

**Worth knowing**
- Numbers on the screens, such as "5 of your last 8 urges", are made-up examples.
- Inter stands in for the iPhone font in these drawings.

**Next**
- The founder picks one. Then a design document to approve, then a build plan.

## 1 January 2027: Learn tab built

**Done**
- A third tab, Learn, with two hubs and 14 articles: eight on impulse buying, six on OCD. See [the screens](design/learn-app.png).
- Each article lists its sources, and a link opens in your browser. Every OCD page has a button that calls Tele MANAS, and so does the article on buying that feels out of control.
- The articles are files inside the app, so they work without internet. Cartnap has no code that records what anyone reads. It starts on Today, and returns there after five minutes away.
- 151 automatic tests: 99 for rules, storage and articles, 13 for the app's logic and 39 that tap through the real screens. Checked in light, dark and the largest text size.

**Learned while writing**
- Thirteen sources could only be read as summaries. The articles label them "(summary)" and say less because of it.
- 112.gov.in opened as an empty page, so the emergency number cites a government release from 2023. One shop trick list comes from a draft from September 2023, labelled "(draft)", because the final notice only names the tricks.
- People with OCD can also have compulsive buying, and compulsive buying can bring relief too. The article on telling the two apart says so, and points to a doctor instead of a test.
- Corrections to [the OCD research](research/07-ocd.md): a third version of the long Tele MANAS number, and who can search the register of psychologists.

**Changed from the design**
- Long lists in Learn slide under the tab bar. Settings still stops at a hard line just above it.
- All articles say "2 min". The design guessed 3 for most.
- If the call does not start, the card says so and gives the number to dial elsewhere.
- The help card also says "In danger right now? Call 112." The Figma screens do not show that line yet.

**Fixed after a fresh review** (nothing critical)
- **Self-control:** the first article said it had no clear link with impulse buying. That was half the story: weak on its own, strong once the same review looked at all causes together. The article, the research and both designs are corrected.
- **Emergencies:** only one page gave 112. Now every page with the help card does, and the article on obsessions separates unwanted thoughts from wanting to hurt yourself.
- **Coming back:** swiping Cartnap away on an OCD article and returning later showed the article again. After five minutes away it now opens on Today.
- **A cancelled call** could have been reported as "This phone can’t start the call". The new words are true either way.
- **Honest evidence:** the pausing study counted only people who stayed six weeks, and one of its authors made the app. The explanation for UPI spending is common, not proven. Both articles now say so.
- A source whose page offers an OCD quiz was replaced, a sentence too close to the NHS page was rewritten, and a test about dates that could never fail now can.

**Left for later**
- The test for long titles at the largest text would miss a title cut off after two lines.
- A reminder tapped within five minutes of leaving an article opens that article, not Today.

**Left out on purpose**
- A review found medicine for compulsive buying no better than a dummy pill. The article does not mention it, because somebody could stop a medicine they take for another reason.

**On the founder's iPhone**
- This version is installed over the earlier one and opens in 166 and 167 ms. The target is under 400 ms. A third recording failed because the Mac lost contact with the phone.
- It stops opening on 8 January 2027, when the free Apple signature ends.

**Not tested yet**
- Real calls, airplane mode and the other Learn rows in the [iPhone checks](iphone-checks.md).

**Approved**
- The founder approved all 14 articles on 1 January 2027, after this version was installed on the iPhone.

**Next**
- The Learn rows in the [iPhone checks](iphone-checks.md).
- Before public launch, a mental health professional reads the OCD articles and the one on buying that feels out of control. Until then those pages say that nobody has.

## 1 January 2027: Learn tab designed

**Done**
- [Design](superpowers/specs/2027-01-01-learn-tab-design.md) for a Learn tab with two hubs: eight articles on impulse buying and six on OCD.
- Five screens on a new Figma page, in light and dark. See [the screens](design/learn-screens.png). Two articles are written in full, one for each hub.
- [Research on OCD](research/07-ocd.md) from the NHS, NICE, NIMH, OCD Action and the Government of India.

**Decided**
- OCD stays apart from shopping, and the hub may name therapy and treatment: [decision 0012](decisions/0012-learn-tab-and-ocd-hub.md).
- Articles are our own and ship inside the app. Cartnap does not record what anyone reads.
- The later "Learned" tab becomes "Patterns", because "Learn" and "Learned" would be easy to mix up.

**Learned**
- OCD compulsions bring relief, not pleasure. That makes OCD a different problem from impulse buying, so Cartnap's pause is never offered for it.
- Reading about a worry again and again can be part of OCD. The hub has no streaks, reminders or "read next".
- Two official pages give different long numbers for Tele MANAS. Only 14416 is used.

**Approved and planned**
- The founder approved the screens. The [build plan](superpowers/plans/2027-01-01-learn-tab.md) has six tasks: reading articles, writing both sets, the tab, the article page, and proving it.
- Checked first: one folder of article files per language loads on Mac and iPhone, and the simulator refuses to dial 14416, so a failed call can be tested.

**Next**
- The founder reads the plan. Then the app.
- Before public launch, a mental health professional reads the OCD articles.

## 1 January 2027: Cartnap on a real iPhone

**Done**
- Installed on the founder's iPhone 13 Pro with a free Apple ID. The app, the share button and their shared folder were all accepted.
- It opens in 228 ms the first time, and 304 and 160 ms after that. The target is under 400 ms. Two more recordings were empty because the phone had locked itself.

**Next**
- The other [iPhone checks](iphone-checks.md): shops, photos, airplane mode and a reminder. This copy of the app stops opening on 8 January and then needs installing again.

## 1 January 2027: Phase 2 app built

**Done**
- The app runs on the iOS 27.3 simulator: pause, hold, three questions, Today list, deciding, share button, photos, private reminders and your own hold amounts. See [the screens](design/phase-2-screens.png).
- 123 automatic tests pass: 82 for rules and storage, 13 for the app's logic and 28 that tap through the real screens.
- Every screen checked in light, dark and the largest text size. With Reduce Motion on, the goat stays still and only the ring around it fades.
- The share button saves files instead of writing to the database: [decision 0011](decisions/0011-share-button-writes-files.md).
- A fresh reviewer read the whole branch: nothing critical, six important findings, all fixed with tests first. Ten minor ones are listed below.

**Fixed after the review**
- **Prices:** "₹1.5 lakh" was read as ₹1.50 and "EMI from ₹416 p.m." as ₹416, so the biggest purchases got no wait. An unclear price, or two different ones, now counts as no price and waits 24 hours.
- **Leaving halfway:** answers are now saved half a second after the last change, not only at the end.
- **Same product twice:** Amazon and Flipkart links are compared by product code. Two different names from one link, such as a shop's Instagram page, stay two items.
- **Late photos:** a photo that is still loading from iCloud is saved when it arrives, even after the questions.
- **Reminders:** "Not now" had no way back. Settings now has a Reminders part, which the designs did not have.
- **Skip it** always closes the screen, even when the phone cannot save.

**Left for later**
- Before Phase 3 adds anything to an item: one unreadable record hides the whole list.
- Small: the list says "Nothing on hold" above its own error message and for a moment at every start. Two very quick answers are both saved. Setting the clock back during the questions drops the last answers. Importing can delete a shared file rewritten in the same instant. A shared photo is not shown during the questions. A delivered reminder stays after the item is decided. A missing shared folder gives no message. Buying a shared item again leaves the earlier hold. VoiceOver does not read out "I can’t read that price".

**Learned**
- A screen can pass its test and still be blank. An empty bottom bar once covered two screens, and the tests only asked whether the text existed. They now tap what they check.
- Long names were cut off even with room to spare, because a full-height column squeezes its text. Two tests now measure the wrapped text.
- The simulator has a camera now, but it never delivers a picture. Opening, cancelling and refusing it are tested. Taking a photo is not.
- If you swipe Cartnap's share sheet away early, Apple's own share sheet stays open behind it. The item is still on hold.
- The simulator hides its keyboard while a test types and brings it back at the next touch. That moved a button away from the tap and failed one test. The film of the test showed it, and the app was fine.

**Not tested yet**
- Anything on a real iPhone: real shop apps, the camera, a reminder arriving while the app is closed, and airplane mode. Steps are in [iPhone checks](iphone-checks.md). Phase 2 is not finished until an item from an online shop and one from a physical store are both on hold there.
- The share test app stays until the shop results are written down.

**Next**
- Founder runs the iPhone checks. Each shop that hands over an odd name or price gets a fix and a test sample.
- Then the Phase 3 plan: day count, evening check-in, home screen widget and regret check.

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
