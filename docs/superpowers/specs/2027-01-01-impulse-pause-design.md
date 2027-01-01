# Impulse pause app: research, product plan and architecture

Working title only. Repo: https://github.com/suhail369/impulse-buy (public, empty today).

## Context

You buy things on impulse and regret them after delivery. You want an iOS app that catches the impulse, makes stopping feel rewarding the way Duolingo does, and also covers other rash decisions. It must work for you first, then go public. Android comes later.

**Outcome wanted:** fewer regretted purchases, measured by your own regret check-ins, not by screen time in our app.

**Approving this plan starts Phase 0 (push research, decisions and this plan to your public repo) and Phase 1 (designs and two technical tests).** App screens are not coded until you approve the Phase 1 designs.

### What you decided

| Topic | Your answer |
|---|---|
| Where it happens | Shopping apps, websites, social ads, physical stores |
| Triggers | Boredom, stress or low mood, sales, new-hobby excitement |
| Other decisions | Heated messages, big life moves, saying yes too fast, food or late nights |
| Goal | You first, then public |
| Strictness | User picks the level |
| Personality | Cheeky character |
| Apple Developer account | Not yet |
| Market | India first, then global |
| Build approach | Capture core first, blocker second |
| Repo | Stays public, log everything |

## What the research says

### Why we do it
- **Excitement drives it more than sadness.** Across 231 samples, positive mood correlates .30 with impulse buying, negative mood only .09 ([Iyer 2020](https://publications.aston.ac.uk/id/eprint/39607)).
- **Shops engineer it.** 200 top US retail sites averaged 19 impulse features each; 69% used urgency ([Moser 2019](https://www.si.umich.edu/about-umsi/news/online-retailer-tactics-and-impulse-buying-consumers-welcome-tools-avoid-it)). Scarcity raises purchase intention (δ=.31, [Barton 2022](https://pure.bond.edu.au/ws/portalfiles/portal/182976505/Scarcity_tactics_in_marketing.pdf)).
- **Easy payment adds to it.** Customers who enrolled in one-click spent 28.5% more afterwards (not randomised, [Cornell](https://news.cornell.edu/node/325992)). Buy-now-pay-later raised purchase probability from 16.6% to 25.6% ([Maesen & Ang](https://eprints.whiterose.ac.uk/216782)).
- **Wanting beats having.** Highly materialistic buyers feel a rise before buying and a drop after ([Richins 2013](https://ideas.repec.org/a/oup/jconrs/doi10.1086-669256.html)). This fits your regret after delivery.
- **It is not only weak willpower.** Self-control was a weak predictor on its own but a strong one in the full model of the same review (corrected on 1 January 2027). "Ego depletion" failed two large replications.

### What stops it
| Method | Evidence |
|---|---|
| Short pause with a visible "Not now" button | 36% of app opens abandoned; the dismiss button mattered most ([PNAS 2023](https://pmc.ncbi.nlm.nih.gov/articles/PMC9974409)). Social apps, not shopping |
| About 2 minutes of reflecting on the actual product | Urge fell 5.5 to 3.2 out of 7; plain waiting did nothing significant ([Han 2021](https://www.bckwon.com/pdf/purchase.pdf), n=107) |
| Waiting 24 hours to 1 week | Cut desire; longer worked better ([2026 trial](https://globalresearchspace.com/space?star=W7248785223), n=1,180, abstract only) |
| If-then plans | Strong in general, one lab study on spending |
| "Keep this money for your goal" line | Real but small (d=.22) |

### What backfires
- A bare countdown, or waiting while still inside the shop.
- Shame after a slip, or a streak that shows only the loss.
- Points for resisting: people invent urges or hide slips.
- Delaying big life decisions forever. In a coin-toss experiment, people nudged towards change were happier 6 months later ([Levitt 2021](https://econpapers.repec.org/RePEc:oup:restud:v:88:y:2021:i:1:p:378-405.)).

### Limits of this evidence
Most studies measure stated urge, not real spending. I found no long-term trial of an app like this, and no source for "urges pass in 20 minutes". The app will not claim either.

### Competitors: crowded, but nobody has traction
A sweep of the US App Store found about 168 direct impulse-buying apps. 134 launched in 2026, 111 have zero ratings, and only two have more than 100. (Heuristic count from store data; no app was installed.)

| App | What it does | US ratings | Gap we can use |
|---|---|---|---|
| [ThinkTwice](https://apps.apple.com/us/app/id6757983716) | Price as work hours | 204 | Mostly a calculator |
| [Cartless](https://apps.apple.com/us/app/id6778073110) | Skip/buy log | 155 | No interruption |
| [mallow](https://apps.apple.com/us/app/id6738301938) | Cooldown wishlist, streaks, gentle tone | 43 | No interruption |
| [On Hold](https://apps.apple.com/us/app/id6761416859) | Blocker, 30/90-day regret check | 0 | No streak or character |
| [BuyJury](https://apps.apple.com/us/app/id6821018641) | Hold, friend votes, pet, streak | 0 | Two months old, light regret check |
| [Nah, I'm OK](https://apps.apple.com/us/app/id6813944683) | **Closest in spirit.** Cheeky anti-algorithm tone, price-tag photo, share button, 48h reminder, badges, widget, free, no account | 0 | Counts money not spent; listing shows no blocker, regret check or reflection |
| [one sec](https://apps.apple.com/us/app/id1532875441) | Pause before any app | 24,111 | Not about buying; could add it |
| [Opal](https://apps.apple.com/us/app/id1497465230) | Screen-time blocker | 93,840 | Same |
| [Finch](https://apps.apple.com/us/app/id1528595748) | Self-care pet | 790,379 | Shows a kind character can scale |

- **Our idea is not unique on paper.** BuyJury lists all four of blocker, hold list, progression and regret check. Nobody has shown the combination works.
- **Why they stay small:** paying to save money feels absurd. All 8 written Yielded reviews read, and all negative ThinkTwice and Stop Impulse Buying reviews read, objected to paying. The apps are also near-clones.
- **Other life decisions:** no broad app has traction. One narrow one does ([Zero Contact](https://apps.apple.com/us/app/id6758761797), 640 ratings, stops texting an ex). So shopping leads.
- **Demand is real but seasonal:** 26% of Americans say they have tried a no-spend January ([NerdWallet](https://www.nerdwallet.com/finance/studies/no-spend-january)).

**How we differ**
1. **Regret changes the product.** Your own past regrets set the prompts and suggested waits. On Hold checks regret, but its listing shows no progression around it.
2. **A considered purchase is a win.** Most rivals count money not spent.
3. **Slips are safe to log.** They keep the streak and teach the app.
4. **One habit for several decisions,** led by shopping.

A free core and a cheeky tone are needed, but they are not differentiators: "Nah, I'm OK" already has both.

### India: what changes
| Fact | What it means for the app |
|---|---|
| **UPI removes the pain of paying.** About 75% of 276 surveyed users said they spend more because of it, and many said it reduced guilt ([IIIT Delhi study](https://arxiv.org/abs/2401.09937), self-reported) | Catch the urge before checkout. Never block payment apps, because people need them |
| **10-minute delivery makes small impulses constant.** One 2025 survey reportedly found 37% buy unplanned items on these apps (search summary only) | A 24-hour hold makes no sense for snacks. Quick delivery gets its own short flow |
| **The India App Store is open.** The top impulse-buying app I found there has 3 ratings. Opal has 12,396, so people do use this kind of app | Little local competition, but no proof of demand yet |
| **iPhone is only about 5-8% of Indian phones** ([Counterpoint](https://counterpointresearch.com/xmlrpc.php/insights/global-smartphone-os-market-share), [StatCounter](https://gs.statcounter.com/os-market-share/mobile-/india)) | iOS is right for you and for testing. An India business needs Android, so that choice comes at Phase 6, not "someday" |
| **India bans 13 named shop tricks,** including false urgency, basket sneaking, confirm shaming, subscription traps and drip pricing ([2023 guidelines](https://www.scconline.com/blog/post/2023/12/04/ccpa-notifies-guidelines-for-prevention-and-regulation-of-dark-patterns-2023-legal-news/)) | The character teaches you to spot them. Our own paywall must obey them too |
| **Apple accepts UPI Autopay for subscriptions** ([Apple](https://support.apple.com/en-in/108110)) | No separate payment system needed |

**Honest business view:** the median new subscription app earns about $72 a month after a year ([RevenueCat](https://www.revenuecat.com/state-of-subscription-apps-2026/)). This supports your "me first" choice. Phase 6 is a real go/no-go, not a formality.

## Product

**Promise:** "Buy it on purpose, or not at all." The app never forbids. It turns a reflex into a choice.

**Rule that governs every feature:** reward showing up and honesty, not resisting. A quiet day, a pause and an admitted slip earn the same.

### Core loop
1. **Trigger:** urge, caught by share button (online), widget or photo of the item or price tag (physical stores), or, from Phase 4, a pause screen over the shop.
2. **Action:** pause 6-10 seconds, then "Skip it" or "Hold it".
3. **Reward:** the character reacts now; later you see whether the want survived.
4. **Investment:** your reasons, regret ratings and trigger map make the next pause sharper.

```
 PAUSE                 REFLECT (~2 min)         HOLD LIST
┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐
│   (character      │  │ Noise-cancelling │  │ Ready to decide  │
│    breathes)      │  │ headphones ₹4,999│  │  Headphones  1/7 │
│                   │  │ What do you own  │  │  still want it?  │
│ "Only 2 left!"    │  │ that does this?  │  │ [Let go] [Buy on │
│  Sure. Forever.   │  │ [______________] │  │          purpose]│
│                   │  │ Want it: 1..7    │  │ Cooling off      │
│ [   Skip it     ] │  │ Excited / bored /│  │  Jacket   2 days │
│ [   Hold it     ] │  │ stressed / sale  │  │  Course   5 days │
└──────────────────┘  └──────────────────┘  └──────────────────┘
```

### Hold times (your own amounts, set in onboarding)
| Tier | Starting amount | Default wait |
|---|---|---|
| Small | Under ₹500 | Pause and reflect only |
| Medium | ₹500 to ₹3,000 | 24 hours |
| Large | ₹3,000 to ₹15,000 | 72 hours |
| Huge | Over ₹15,000 | 7 days |

Wait lengths are backed by research. The rupee amounts and tying waits to price are my design choices. EMI purchases use the full price, never the monthly figure. Anything captured late at night holds at least until morning (also my choice; late-night evidence is weak).

### Other decisions
| Type | Flow |
|---|---|
| Heated message | Longer calming breath, write it as a draft here, re-read later. Calming reduces anger; venting does not |
| Saying yes too fast | "Would you do it if it were tomorrow?", overnight hold, ready-made "let me get back to you" reply |
| Food and 10-minute delivery (Swiggy, Zomato, Blinkit, Zepto) | Short pause, then "what did you open this for?" and an optional limit you set, such as one basket a day. No calories, no binge tracking (clinical risk) |
| Big sales (Diwali, Big Billion Days, Great Indian Festival) | Write your list and limit while calm, before the sale. During it, anything off the list goes on hold |
| Late nights | Night window that holds everything until morning |
| Big life move | Written reasons, a "what could go wrong" step, and a **fixed decision date**. No push towards "don't", no points, character stays quiet |

### Duolingo hooks: use and refuse
| Use or adapt | Refuse |
|---|---|
| Streak = days you showed up, slips included | Leagues or public "money saved" |
| 2 automatic rest days a week, never sold | Hearts or energy that block help |
| 40-second evening check-in: quiet / paused / slipped, resolve holds, plan tomorrow | Gem shop (trains impulse buying) |
| Home widget with character and one-tap Pause | Paid streak repair, wagers |
| First pause before any setup or account | Countdown paywalls, fake discounts |
| "I'm committing to…" button | Guilt-tripping notifications |
| Weekly quest: spot your trigger, or spot a banned shop trick | Rewards that grow with number of urges |

- **Growth:** one flat reward per day. The character evolves with lifetime days, so a broken streak never erases it. Unlock content varies, but is never bought or time-limited.
- **After a slip:** streak stays. Three questions (what, what set it off, what next time), plus a reminder before the return or cancel window closes. That catches regret after delivery while it can still be undone.
- **Bought after waiting** counts as success, not a slip.
- **Regret check:** 7 and 30 days after any purchase, compare expected joy with actual joy. This is the feature that teaches you your own pattern.

### Character
You picked cheeky. Guilt after a slip raises relapse risk, so the character is **cheeky at shops and their tricks, never at you**. It never suffers or dies. Its look is chosen in Phase 1. English first; Phase 1 also shows sample lines with a Hinglish flavour for you to judge.

**App name is open.** Pause, Hold, Cooldown, Sleep On It, Second Thought, Unbuy, Resist and Wait are all taken by direct rivals. "Nah" suits the tone, but "Nah, I'm OK: Impulse Buying" already exists. Phase 1 brings 5 candidates checked against both stores and trademark registers.

### Strictness levels
| Level | Behaviour once the blocker ships |
|---|---|
| Gentle | Pause screen, continue straight away |
| Firm (default) | Pause and reflection, then a 15-minute pass |
| Hard | Shop closed until the hold ends; loosening the level takes effect next day |

### Scope
- **First version:** purchases, food and quick delivery, sale plan, return reminder, night window, heated messages, saying yes, big-move journal, hold list, check-in, streak, regret check, widget, share button, photo capture.
- **Next:** shop blocker, Live Activity, Watch capture, insights.
- **Later:** Android, opt-in buddy, on-device AI phrasing, iCloud sync, Safari extension.
- **Not doing:** bank linking, budgeting, social feed, treatment claims.

## Architecture

**Approaches considered:** blocker first (strongest moment, but stuck if Apple stalls and misses physical stores); capture only (smallest, but relies on memory mid-urge); **capture then blocker (you picked)**.

**Stack (my calls):** Swift 6, SwiftUI, SwiftData, StoreKit 2. No server and no account in version one. Cross-platform frameworks save little, because blocker and widgets must be native anyway.

```
 App (SwiftUI)   Widgets/Controls   Share extension   Shield + Monitor (Phase 4)
      │                │                  │                   │
      └──────┬─────────┴──────────────────┘                   │
         PauseStore (SwiftData, App Group)  ──snapshot.json──▶│
             │                                                │
         PauseCore (plain Swift: rules, tiers, streak, rewards)
```

| Module | Job |
|---|---|
| `PauseCore` | Pure logic with injected clock. No Apple UI or storage imports, so it can move to Android |
| `PauseStore` | SwiftData behind repository protocols |
| `PauseGuard` | Wraps Screen Time behind a protocol, so the app runs without the entitlement |
| `PauseUI` | Colours, type, character animation, shared components |
| App + extensions | Thin screens only |

**Data model**
- `Decision`: kind, title, price in minor units, currency, link, photo, state
- `PauseSession`: mood, urge before and after, reasons, alternative owned, expected joy
- `Hold`: tier, end time, outcome (let go / bought on purpose / slipped)
- `RegretCheck`: due date, actual joy, would buy again
- `DayEntry`: local day, quiet / paused / slipped / rest
- `Rule`, `IfThenPlan`, `Goal`

**Rules that prevent known failures**
- Only the app opens the database. The share button leaves one file per item for the app to import ([0011](../../decisions/0011-share-button-writes-files.md)).
- Monitor extension has a 6 MB memory limit: it reads a small snapshot file, never the database.
- The shield cannot take text or name the shop, so its button opens our app for reflection.
- Re-check shields on every launch and show "protection on/off". A system fault never breaks a streak.
- Streak uses the user's local day; tested across time zones and clock changes.
- Timers are scheduled local notifications, not background polling.

**Minimum iOS: 26.5.** It adds the shield button that opens our app (confirmed in your installed Xcode 27.3 SDK). About 89% of devices in TelemetryDeck's global sample run it, and at least 74% of iPhones in India ([StatCounter](https://gs.statcounter.com/ios-version-market-share/mobile/india), November 2026). If the device test fails, fall back to 26.0 and a notification.

## Optimisation and quality targets
- First frame under 400 ms; widget tap to pause screen with no network and no login.
- No background polling; crashes, hangs and battery tracked with MetricKit.
- Photos downsampled on save. App under 40 MB (my target).
- Dynamic Type, VoiceOver, Reduce Motion and contrast from the first screen.
- All text in string catalogues, ready for Hindi. Rupee first, Indian digit grouping (₹1,50,000), other currencies through system formatters.

## Privacy and safety
- Data stays on the device. Screen Time data never leaves it, and Apple's licence forbids that anyway.
- Lock-screen text stays neutral: "Something is ready to decide", never the item.
- No analytics in your own phase. Opt-in, anonymous events later (TelemetryDeck).
- Export and delete everything from Settings.
- Optional, non-diagnostic self-check that points to professional help. No streak pressure for anyone who flags. In India it shows Tele MANAS, the government's free 24-hour helpline (14416). Contacts are re-checked before release.
- India's data protection law (DPDP) reaches its main duties around 13 May 2027. Keeping data on the phone should keep our duties small; get legal confirmation before public launch.
- Avoid "addiction", "therapy", "treatment" in the app and store listing. The Learn tab has a narrow exception: [decision 0012](../../decisions/0012-learn-tab-and-ocd-hub.md).

## Ready for public

**Money (decide after testing):** pause, holds, streak and basic blocking stay free. Apple's guideline 4.10 names Screen Time as something you may not charge for. Paid tier covers insights, programmes and character packs included in the subscription. Rivals charge about $13-50 a year; my starting guess is the low end, near mallow's $24.99 globally. India gets its own lower price; ₹499-799 a year is a guess to test in Phase 6. The paywall has the same price tomorrow, a "sleep on it" button and a reminder before renewal.

**Launch checklist**
- Developer account ($99 a year), then Family Controls request for the app and each extension
- Privacy policy, privacy labels, privacy manifest, age rating, EU trader status
- Small Business Program (15% commission), clear subscription terms, restore purchases
- Review notes and demo video for Screen Time use
- Store listing leads with managing your own shopping apps; other decisions are a journal feature, because Apple requires a primary purpose

**Targets (proposals):** day-1 return 30%, day-7 15%, day-30 7%. Typical health and fitness apps get about 20% / 8% / 3-4%.

## Phases

| Phase | Work | Done when |
|---|---|---|
| **0. Log** | Repo set up, research, decisions and this plan pushed | You can read it all on GitHub |
| **1. Design and tests** | Name, character and key screens in your Claude-testing Figma file. Test A: share button from Amazon India, Flipkart, Myntra, Blinkit, Instagram. Test B: shield button opens app on a real iPhone (needs paid account) | You approve the look; both tests have a written result |
| **2. Core** | `PauseCore`, `PauseStore`, pause, reflect, hold list, share button, photo capture | You can hold a real item from an online shop and from a physical store |
| **3. Hooks** | Check-in, streak, character growth, widget, regret check, other decision types | A full day works from the widget and one reminder |
| **4. Blocker** | Shield, monitor, strictness levels | A chosen shop is paused, passed and re-locked |
| **5. You** | 4 weeks of your own use | 4+ check-ins a week, and you'd miss it if removed |
| **6. Testers** | 10-20 people in India on TestFlight. **Go/no-go for public,** and choose: iOS worldwide next, or Android for India | Most still check in after 4 weeks, and some say they would pay. Too few people for reliable percentages |
| **7. Public** | Paid tier, store listing, India launch, then global | Approved and live |

Apply for the developer account during Phase 1. Approval of the blocker request has no published timing; reports range from one day to over a month. Phases 2 and 3 do not need it.

## Logging to GitHub

Set up git in this folder with `origin` set to the repo. First commit goes to `main`; later work uses branches and pull requests.

```
README.md                         what it is, current status
docs/LOG.md                       dated journal: done, decided, learned, next
docs/research/01-psychology.md    … 02-methods, 03-gamification, 04-competitors, 05-ios
docs/decisions/0001-*.md          one short file per decision and its reason
docs/superpowers/specs/           this plan as the design document
docs/superpowers/plans/           step-by-step build plan per phase
```

- `docs/LOG.md` is updated in the same commit as the work it describes.
- Research files are the full researcher reports, with their "could not verify" sections kept, plus corrections I found later (such as the "Nah" name).
- Public repo, so: no keys, no signing files, no work details, no email. Commits already use your GitHub no-reply address.

## Risks

| Risk | Answer |
|---|---|
| Apple delays or refuses blocker approval | Phases 2-3 stand alone; Shortcuts automation as fallback |
| Shield button fails for adult's own phone | Test B before Phase 4 design; notification fallback |
| Pause becomes a reflex and stops working | Rotate prompts, use your own past regrets, watch skip rate over time |
| Users forget the app mid-urge | Widget, Action button, share button, then blocker |
| Scope creep from "all life decisions" | One engine with small templates; purchases lead |
| Crowded store, weak discovery | Prove it on you and testers before spending on launch; grow through short videos mocking shop tricks, timed for the Diwali sales in India and January elsewhere |
| Few iPhones in India | Rules live in `PauseCore`, free of Apple code, so Android can follow without a rethink |
| one sec or Opal copies it | Regret history and character are harder to copy than a pause screen |
| Success means people need it less | Accept it. Check-in and other decisions give reasons to stay; no tricks to hold them |

## Verification
- **Logic:** unit tests written first for tiers, holds, streak, rest days, time zones and the one-reward-a-day rule.
- **Flows:** UI tests for capture, pause, hold, resolve, slip and regret check, using a fake clock.
- **Simulator:** screenshots of every screen in light, dark, largest text and Reduce Motion.
- **Real iPhone:** share from real shops, widget tap, shield, re-lock, reboot, permission revoked.
- **Speed:** launch time and memory measured in Instruments against the targets above.
- **Does it work:** your urge before and after, share of holds let go, and regret at 7 and 30 days.
