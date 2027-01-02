# Tag Album: design

**Date:** 2 January 2027. **Status:** direction picked by the founder; this document waits for approval. No app code before that.
**Builds on:** [the main design](2027-01-01-impulse-pause-design.md), which this replaces for the look, Today, the end of a pause and most of Phase 3. Decisions [0002](../../decisions/0002-reward-showing-up-not-resisting.md), [0005](../../decisions/0005-cheeky-at-shops-never-at-you.md), [0007](../../decisions/0007-clinical-limits.md) and [0012](../../decisions/0012-learn-tab-and-ocd-hub.md) still stand.
**Look at:** [three directions](../../design/three-directions.png), [the success moment as stills](../../design/tag-moment.png), and [the same moment moving](../../design/tag-moment.html) (download it and open it in a browser). All of it is on the page "Cartnap – New look" in [Figma](https://www.figma.com/design/nhmvIoTDMvJeQCRMCirZfZ/Claude-testing?node-id=149-681).

In this document **"founder"** marks what the founder asked for or chose. Everything else is a proposal.

## Why

**Founder:** the current design is not good enough, in look and in liveliness. The app should use six hooks that bring people back: a feeling that opens it, an easy main action, a default already picked, rewards that vary, always a next step, and something of your own that builds up. Success moments should feel as good as Duolingo, Headspace or Ahead. The interface should follow Emil Kowalski's design skills and Apple's principles for interfaces and motion.

**What is wrong today**
- The app only fits the moment you already want something. Boredom and stress, two of the founder's own triggers, have no way in.
- Holding an item takes four taps after the pause.
- Every path ends on the same screen with "Done". The jokes never change.
- The history you save is never shown back to you.

**What it is for:** fewer regretted purchases. Coming back daily is only useful if it makes the pause easier to reach when an urge comes.

## Goals

- From opening the app to a finished check-in: one tap on a quiet day.
- From "I’m tempted" to a saved nap: one tap after the pause.
- A reason to open Cartnap when bored or stressed, before a shop gets opened.
- One new thing to keep each day, earned by showing up and being honest.
- Once you have caught eight urges, the album can tell you something true about yourself that you had not noticed.
- Motion that feels physical, answers at once and never makes you wait.

**Not goals:** the 7 and 30 day regret check, other kinds of decisions, sharing tags, an evening plan, the shop blocker, Android, sounds.

**It fails if**
- people open it out of guilt or to protect a number
- people invent urges to earn tags
- collecting tags starts to feel like shopping
- someone stressed meets a shouting poster
- the animation is something you wait through by day ten

## Limits that stay

- One reward a day. A quiet day, a pause and an admitted slip earn exactly the same. It never depends on how many urges you had, on prices or on money saved.
- What you get varies. How much you get never does. No rarity, no odds, no "12 of 60", no opening for a second try, nothing that expires, nothing for sale.
- Jokes aim at shops, never at you. The goat never suffers, sulks or dies.
- No new notifications. The one reminder when a nap is over stays as it is, without the item's name.
- The OCD pages and the article "When buying feels out of control" keep their plain design: no goat, tags, day count, patterns or "read next".
- Everything stays on the phone. No account, no network, no third-party code.
- iOS 26.5 or newer. Only the app opens the database; the share button writes files ([0011](../../decisions/0011-share-button-writes-files.md)).

## Approaches

| Approach | Good | Bad |
|---|---|---|
| A. Goat's Hill | Warmest. Shows time passing | Most drawing work. Closest to other habit apps. Slowest to show you anything about yourself |
| **B. Tag Album (founder's pick)** | Funny, bold, clearly against shops. A tag is small to draw and easy to vary | Loud. Needs care for stress and for reading. Collecting could drift towards shopping |
| C. Four Feelings | Calmest and most useful patterns | Least playful. Little reason to return in week one |

**From C into B, later:** a month of feelings as colours. The feelings are stored from the first day so this stays possible.

## The six hooks

| Hook | In Cartnap | Where it stops |
|---|---|---|
| The Itch | Four feelings on the first screen: tempted, bored, stressed, all quiet | We never create the feeling. No notification tries to |
| The Lazy Thumb | One tap ends a quiet day. One tap naps an item | The pause itself stays. It is the point of the app |
| The Paved Path | The nap length is chosen for you. One next step is picked for you | "Skip it", "Buy it anyway" and "That’s it for today" are always in reach |
| The Slot Machine | You never know what today's tag says | Content only, once a day, no gamble |
| The Bottomless Pit | One useful next step after each thing you finish | The chain is short and ends by itself |
| The Piggy Bank | Your album and your patterns | Delete everything in Settings, at any time |

## What people see

Four tabs: **Today, Album, Learn, Settings.** The Patterns tab planned earlier becomes part of Album.

### Today

Blue. The weekday and "Day 12" at the top, the goat behind a big price tag, one card below.

- **Day number:** days you have shown up, today included. It only goes up and never resets.
- **The tag** asks "What’s up?" and has four buttons, always in the same place: I’m tempted, I’m bored, I’m stressed, All quiet. After the day's first answer it asks "Anything else?".
- **A small link under the buttons:** "I already bought it", so a slip can be logged honestly.
- **The card below** is the next step (see further down). It is absent when there is nothing to do.
- **A line under the card,** "1 ready, 2 napping", opens the list of naps. It is there whenever something is ready or napping, so the card never stands between you and your items.
- The one-time offer of reminders appears in the card's place, as it does today.

"Nap" replaces "hold" everywhere: an item naps, and then the nap is over.

**The list of naps** shows what is ready first, then what is napping. Today a napping item cannot be opened. Now it can: answer or change the questions, let it go, or say "I already bought it". "Buy it on purpose" appears only once the nap is over. A reminder opens the decision when one item is ready, and this list when there are more.

### The four answers

| Answer | What happens | Tag earned |
|---|---|---|
| **I’m tempted** | The pause opens at once | When you skip, nap or buy. Leaving halfway saves nothing, as today |
| **I’m bored** | One thing to do away from the phone. "Another" up to three times, then "Done" | On the tap |
| **I’m stressed** | One slow minute, on a quiet screen | On the tap |
| **All quiet** | Nothing opens | On the tap |
| **I already bought it** | Your napping items to pick from, or something else with an optional name and price. Then "Log it". A picked item stops napping and its reminder is cancelled | When logged |

**Pause.** Pink, the big goat, "Chew on it." "Skip it" works at once. After eight seconds "Nap until Monday evening" and "Buy it anyway" appear; their space is kept from the start. The nap button names a day instead of hours. Nap lengths and the rule about nights do not change.
- An item under ₹500 gets "Think it over" instead. That opens the questions and then the decision, as today, because there is no nap in which to ask later.
- An item caught from Today has no name yet. It naps as "Something from Friday evening" until you name it. Adding a price can change the nap's length, and the screen says so.

**Bored.** About 20 written ideas, none of which cost money. You can add your own in Settings, and yours come first.

**Stressed.** The phone's normal background, no poster colours, no goat, no jokes. A circle that grows and shrinks slowly. You can leave at any moment. At the bottom: "Need to talk? Tele MANAS, 14416, free, day and night" and "In danger right now? Call 112."

**Share button.** The same pause in the new look. It ends with "It’s napping", a "Three quick questions" button and "Done". No tag appears there; it waits in the album.

### The success moment

There is no success page. The tag you just tapped turns over, and today's print is on its back. See [the stills](../../design/tag-moment.png).

1. The button sinks under your finger.
2. The tag turns on its hole. Blue fades to lime.
3. While it is still turning, the goat winds up, lunges and bites off a corner. Your phone taps your hand once, on the bite.
4. The bite sets the tag swinging. You can push it, and it follows your finger.
5. "Into the album" sends it to the Album tab. Behind it the tag asks "Anything else?".

After a pause, the bored idea or the slow minute, the same thing happens as you land back on Today.

**Today always opens on the question,** so nothing stands between an urge and "I’m tempted". A tag earned through the share button waits with a dot on the Album tab, and turns over after your next answer that day.

**Saved first, shown second.** The tag is yours the moment it is earned. Leaving halfway loses nothing: the next visit shows the question, and the tag is in the album.

**Quiet version.** After "I’m stressed", the tag fades to its print with no lunge and no tap in the hand, and the print is never a joke. Someone who taps the help line sees no tag at that moment. It waits in the album.

**Later answers the same day** do their job and return to Today. No second tag, no consolation line.

### Today's tag

Exactly one per calendar day, by the phone's own date. The day's first answer earns it, or the first item shared from a shop.

| Kind | Example | How many |
|---|---|---|
| Shop trick | "The forever sale. 'Ends tonight!' Every night." | 20 |
| Goat joke, at shops | | 15 |
| Calm: a small fact from a Learn article, or a kind line | | 25 |
| About you | "Fridays after 10 pm. That’s your hour." | made on your phone from your own patterns |

- **The print:** a small picture, the number, a headline, one line. In the album's grid you see the picture and the colour. About 20 pictures are drawn and shared between the 60 tags.
- **The order:** the 60 are shuffled once on your phone and dealt in turn. Nothing repeats until you have seen all of its kind; then those return as a second print in other colours.
- **After "I’m stressed"** the next calm one is dealt, never a trick, a joke or a pattern. The skipped ones keep their turn. Someone whose days mostly start that way sees calm tags again after 25 such days.
- **About you** takes the place of that day's tag only when a pattern is new or has changed, and at most once a week. The same pattern is never told twice.
- A tag keeps its picture, words and colours for good, even if the app changes them later.
- Every tag is bitten, left or right. The album drawing in B4 shows some whole ones and gets redrawn.
- Tags from days when you only shared an item and never opened the app are in the album with a dot.
- **The founder reads all 60 and the 20 ideas before they ship.**

### The next step

One card, one step, picked in this order:

1. Questions for the item you just napped: its name, price or photo, what you already own that does this, how much you want it, what set it off. All optional.
2. Another item whose nap is over.
3. A new pattern.
4. The Learn article behind today's tag, the first time a tag points to that article. So at most seven times ever. Later the link stays on the tag in the album. Cartnap still does not record what you read: it only looks at which tags you have had.
5. Nothing: "That’s it for today."

One "no" is enough: "That’s it for today" is on every card and ends the chain until tomorrow. Your items stay one tap away in the line below. After "I already bought it", step 4 is "After a buy you regret", each time.

The questions matter more than they look. Thinking about the actual product for about two minutes lowered the urge in the study behind this app, and waiting alone did not. So they are asked first, and asked again when the nap is over if they are still empty.

### Album

- **Your patterns** on top: one card, or "Patterns show up here once there’s something to see." Never a counter towards it, because that would invite made-up urges.
- **Your tags** below, newest first, by month. Tapping one opens it big, from its own place, and it returns there.
- The patterns card opens up to three patterns and the list of everything you caught, with what you decided.

**When a pattern counts:** look at your last eight urges. If five or more share something, that is a pattern. With fewer than eight, there are none.
- **What is an urge:** everything that went through the pause, whether you skipped it, napped it or bought it. "I already bought it" is not counted, because the app knows when you logged it, not when you bought it.
- **What they can share:** a part of the day, a weekday, both together, or what set it off. The most specific one wins.
- **How they ended** is shown only when it is good news: skipped, let go after a nap, or bought on purpose. "Bought anyway" stays in the list of past decisions, where you can find it, and is never turned into a card or a tag.
- **Bored and stressed** follow the same rule for the time of day, each with its own last eight answers.
- Always shown as a count ("5 of your last 8"), never as money and never as a verdict.

### Settings

Adds "Your own ideas" and **"Delete everything"**, which removes items, photos, tags, feelings and ideas after one confirmation. It is needed now that the app stores feelings.

### Widgets

Last in the build order, and can be dropped without hurting the rest. A small one with "I’m tempted", a medium one with the four answers, one for the lock screen, and a shortcut for the Action button and Siri. They show no item names and no day count.

## Look

| | |
|---|---|
| **Colours** | Blue `2740FF`, pink `FFA7D1`, lime `D6F24B`, red `FF4B2B`, ink `111111`, white, page `F3F4F7` |
| **Text on colour** | White on blue (6.4:1). Ink on pink (10.5), lime (15.0) and red (5.7). White on red fails (3.3) and is never used |
| **Lines** | Ink outlines, 4 pt on buttons and cards, 7 pt on the big tag. No shadows, no gradients |
| **Headlines** | Dela Gothic One, only for words we write ourselves |
| **Everything else** | The iPhone's own font: prices, item names, anything you typed, body text, buttons |
| **Light and dark** | Poster screens (Today, pause, tag) look the same in both. Plain screens (Album, Learn, Settings, questions, stressed) have a dark version |

- Dela Gothic One has no ₹ and no Hindi letters. That is why prices and names never use it, and why a Hindi version will need another headline font.
- The colours no longer mean "shop trick", as they did in [decision 0009](../../decisions/0009-look-goats-world.md). Meaning is never carried by colour alone: each answer has words, each pattern has a count.
- Six goat moods are needed: bored stare, mouth open, chewing with eyes shut, sideways glance, kind, proud.

## Interface and motion rules

Taken from Emil Kowalski's [design skills](https://github.com/emilkowalski/skills) (`apple-design`, `emil-design-eng`, `choreograph`), which draw on Apple's talks, and turned into iPhone terms. Their web-only advice does not apply here.

### Interface

- **Answer on touch, not on release.** Every button sinks to 97% the moment a finger lands. It acts when the finger lifts, and sliding off cancels it.
- **Use what the iPhone already gives.** The system tab bar, sheets, back swipe and text sizes. The black tab bar in the drawings stands for the system one, tinted to match. Glass belongs to the tab bar and sheets only, never to tags or cards.
- **Every screen has a way out** in sight, and nothing important depends on a hidden gesture. Pushing the tag is play; the button does the work.
- **Few warnings.** Only "Delete everything" asks first.
- **Large text:** the tag grows with the words and the screen scrolls. The goat shrinks first and then goes. At the largest sizes "Skip it" stays pinned, as today.
- **VoiceOver:** when the tag turns, focus moves to it and reads "Today’s tag", the headline and the line below. The goat's bite is not announced.

### What moves, and what never does

| How often | What | Motion |
|---|---|---|
| Once a day | The tag turning over | The full moment |
| A few times a day | Opening a path, opening a tag from the album | The system's own transitions, which can be grabbed and reversed. A tag grows from its place and returns to it |
| A few times a day | The next-step card changing | Fade, 0.2 s |
| Often | Tabs, lists, questions, Learn, Settings | Nothing of ours |
| Never | OCD pages | Nothing of ours |

If an animation would annoy someone on day ten, it goes. Nothing loops except the two breathing screens.

### The moment, in numbers

Springs are given the way SwiftUI takes them: response in seconds, then damping (1 means no bounce). The [moving version](../../design/tag-moment.html) uses the same formula, so the numbers carry over. They are a starting point and get tuned on a real iPhone.

| Part | Role | Starts | Motion | Why |
|---|---|---|---|---|
| Button | Feedback | finger down | 97%, 0.12 s, ease-out | Heard at once |
| Tag | Lead | finger up | Half turn, spring 0.5 / 0.85 | The one thing to watch |
| Tag words and button | Carried | | Printed on the tag, no motion of their own | One entrance per object |
| Screen colour | Decoration | finger up | Fade, 0.3 s | No sudden jump in brightness |
| Goat, wind-up | Support | 0.16 s | Spring 0.3 / 1 | Overlaps the turn, so it reads as one gesture |
| Goat, lunge | Support | 0.34 s | Spring 0.16 / 1, in front of the tag | |
| Bite, three crumbs, tap in the hand | Accent | 0.46 s | All on the same frame | One cause, one effect |
| Swing | Carried | at the bite | Spring 1.1 / 0.22, about 8° | The bite is what makes it swing |
| Goat, back behind the tag, chewing | Support | 0.46 s | Spring 0.42 / 0.86, chews until 1.25 s | |
| Next-step card, tab bar, header | Static | | Do not move | You can already act |
| Into the album | Lead | on tap | Spring 0.45 / 1, sideways and down separately, tab icon bumps on arrival | Shows where it lives |

- **Nothing blocks.** "Into the album", the next step and the tabs work as soon as they can be seen. Tapping one cancels the rest of the show and leaves the finished state.
- **Pushing the tag:** it follows the finger exactly, resists past 24°, keeps the finger's speed on release and never swings past about 35°.
- **Reduce Motion:** the question fades to the bitten print in 0.2 s. No turn, lunge, crumbs, swing or flight. The tap in the hand stays. Breathing screens change brightness instead of size, as the pause does today.
- **Haptics, three in the whole app:** the bite, a nap being set, a tag arriving in the album. All follow the phone's own setting.

## What other apps do at this moment

Studied on Mobbin, which shows still pictures. Their movement cannot be seen there, so none of ours is copied from them.

| App | Taken | Left out |
|---|---|---|
| [Duolingo, lesson done](https://mobbin.com/screens/e40fbb2d-6f69-4bb6-b27f-8cc5968c95c0) | The character is caught mid-action, and the joke is about what you just did | XP, accuracy, "claim" |
| [Duolingo, a lesson from start to end](https://mobbin.com/flows/706ba483-579e-4628-9903-ba0809870d18) | You return to the same page with the next step lit | Gems and the chest |
| [Headspace, a session from start to end](https://mobbin.com/flows/a7d6a68b-d9af-4e4f-8871-c4fa5e2d6922) | A calm ending, then back to Today with one thing ticked and the next one marked | A question before you may leave |
| [Ahead, something unlocked](https://mobbin.com/screens/7e9b3309-bc26-4ecc-8ae8-3495ab5efc71) | One object in the middle, and a named place where it is kept | Rays and glow |
| [Ahead, lesson done](https://mobbin.com/screens/eff02637-d235-4f75-ba96-34b68740a83f) | | A trophy and a claim about your brain that nobody can back up |
| [Imprint](https://mobbin.com/screens/5a651cb2-4531-4971-86da-bd48199c0701) | One bold outlined picture carries the page | The progress bar |
| [Amy Food Journal](https://mobbin.com/screens/37409061-9ca6-42bd-b9b8-d95758c5abd6) | Hand-drawn daily pictures with heavy lines are worth keeping | Rarity, and a streak needed to earn them |
| [Google Pay](https://mobbin.com/screens/1d658fff-55ed-4f08-a92c-7d59da2ad201), [Swiggy](https://mobbin.com/screens/3f88b5ed-7117-4ee2-9a31-81f37a6790f3) | | Scratch cards. They train the exact reflex this app works against |

## What gets stored

- **Each answer:** time, which of the five, and the item if there is one.
- **Each tag:** the day it belongs to, its number, its picture, words and colours as printed, which article it points to, and whether it has been seen.
- **Your own ideas.**

Existing items, photos and settings on the founder's phone must survive the update, and existing decisions feed the patterns. Earlier days get no tags, so the first day after the update is Day 1. The day is fixed when it is earned: a changed time zone or clock never removes a tag and never gives two for one date.

## Open question for the founder

**A streak, or only the day count?** The main design has a streak with two automatic rest days a week, and the first brief asked for hooks like Duolingo's. This document leaves it out.

- **For a streak:** Duolingo's published tests of streak features raised how many people came back, and Opal's founder calls its streak the year's biggest win for that.
- **Against:** one study found that pointing out a broken streak lowers engagement, more so when people blame themselves. Nobody has tested streaks against a count that only goes up in an app like this. ([Research notes](../../research/03-gamification.md))
- **The proposal:** start with the day count and the album, and look again after the four weeks of use. Adding a streak later is a small change; taking one away is not.

## Left to the builder

- Names, files, data types and the database migration, within the existing packages.
- How the turn, bite and swing are built, as long as the table above holds and every step can be interrupted.
- Exact layout on small and large iPhones.
- Wording of errors and VoiceOver labels, in the same voice as today.
- Ideas, tags, their 20 pictures and the goat drawings are made during the build and shown before they ship.

**Needs the founder's yes during the build:** adding the font file `DelaGothicOne-Regular.ttf` (2.5 MB, from Google Fonts, free under the Open Font License) to the app.

## Order of work

1. The remaining screens in Figma: bored, stressed, questions, decision, naps, album with patterns, Learn, Settings, share button, dark versions. Shown before they are built.
2. The new look on the screens that exist.
3. Rules and storage: answers, days, tags, patterns.
4. Today and the four paths.
5. The success moment and the album.
6. The next step.
7. Patterns and the list of past decisions.
8. Widgets.

## How we know it works

- **Rules, tested before they are written:** one tag per date, the same for each answer; time zones, midnight and a changed clock; no repeats until a kind runs out; calm tags after stress; the eight-and-five pattern rule; the order of next steps; old data still there after the update.
- **Screens, tapped through automatically:** each path to its tag, leaving halfway, a second answer on the same day, a tag from the share button, an item bought while it naps, "That’s it for today", "Delete everything".
- **Looked at:** light, dark, largest text, VoiceOver and Reduce Motion, on the smallest and largest iPhone.
- **Motion on a real iPhone:** filmed and stepped through frame by frame; tapped and pushed halfway; still smooth, and opening the app stays under 400 ms.
- **In use, four weeks:** the founder answers on four or more days a week, can name one thing the album taught them, and would not turn the animation off.
