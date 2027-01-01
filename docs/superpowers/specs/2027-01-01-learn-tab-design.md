# Learn tab: design

**Date:** 1 January 2027. **Status:** approach and content approved by the founder; screens waiting for approval.
**Builds on:** [the main design](2027-01-01-impulse-pause-design.md), [decision 0012](../../decisions/0012-learn-tab-and-ocd-hub.md), [research 07](../../research/07-ocd.md).
**Screens:** page "Cartnap – Learn" in [Figma](https://www.figma.com/design/nhmvIoTDMvJeQCRMCirZfZ/Claude-testing?node-id=107-505), five screens in light and dark. [Picture](../../design/learn-screens.png).

## Why

Cartnap interrupts an urge but never explains it. The founder asked for a knowledge hub with two parts: everything about impulse buying, and everything about OCD and how to overcome it.

## Goals

- Find and read a short, sourced article in two taps, with no internet.
- Explain OCD correctly and make it easy to reach real help.

**Not goals:** search, favourites, comments, articles from a server, an OCD self-test or exercises.

**It fails if** someone takes the OCD hub for a cure, or keeps rereading it to feel safe.

## Approaches

| Approach | Good | Bad |
|---|---|---|
| **Our own articles inside the app (chosen)** | Offline, private, one voice | New articles need an app update |
| Links to trusted sites | Quick, stays current | Needs internet, sends people away |
| Articles from a server | Update any time | Needs a server, breaks "no network" |

## What people see

**Learn tab,** between Today and Settings: two cards, Impulse buying and OCD, each with one line and a number of articles.

**Impulse buying hub:** the goat, then eight articles with reading times.

**OCD hub:** no goat. What OCD is in one sentence, a card to call Tele MANAS, six articles, and a reminder that Cartnap cannot diagnose or treat OCD.

**Article:** title, reading time, a bold first paragraph, short sections, numbered sources that open in the browser, and the date the facts were last checked. Impulse buying articles may have one "Try this" box.

**On every OCD page,** and on "When buying feels out of control": the doctor reminder and the 14416 card. Until a professional has read an article, it says so at the end.

## Articles

About 350 to 600 words each, 2 to 3 minutes. Two are written in full on the Figma page: "Why waiting works" and "Why checking and reassurance feed it".

### Impulse buying

| # | Title | Main point | Sources |
|---|---|---|---|
| 1 | Why we buy on impulse | Excitement drives it more than sadness, and willpower is only part of it | Iyer 2020; the two large ego-depletion replications |
| 2 | Why the buzz fades after delivery | Wanting can feel better than having, for some people more than others | Richins 2013 |
| 3 | Tricks shops use | Urgency and "only 2 left" are built in, and India bans several of them | Moser 2019, Barton 2022, the 2023 guidelines |
| 4 | Why UPI makes spending easy | Paying that you barely notice makes it easier to spend a little more | IIIT Delhi, Schomburgk 2024 |
| 5 | Why waiting works | A day to a week cools the want. Waiting while still in the shop does not | 2026 trial, Moser's 2020 data |
| 6 | What to do in the moment | Two minutes of thinking about the actual item beats just waiting | Han 2021, PNAS 2023 |
| 7 | After a buy you regret | Use the return window, skip the shame, plan for next time | ten Broeke 2023, if-then plans |
| 8 | When buying feels out of control | The signs, how common it is, and that help exists | Maraz 2016, the 2023 review |

### OCD

| # | Title | Main point | Sources |
|---|---|---|---|
| 1 | What OCD is and isn't | A health condition, not being tidy. Everyone double-checks sometimes | NIMH, NHS |
| 2 | Obsessions and compulsions | The loop: thought, distress, compulsion, short relief, and back again | NHS |
| 3 | OCD or impulse buying? | Relief from distress against chasing a good feeling. Someone can have both | NIMH, Iyer 2020 |
| 4 | Why checking and reassurance feed it | Relief now, more doubt later. Includes rereading this app | NHS, OCD Action, Psych Central |
| 5 | What helps: talking therapy and medicine | CBT with ERP, medicine or both, and what each is like | NHS, NICE |
| 6 | Finding help in India | 14416, a doctor, a specialist clinic, and what to say first | Government of India, RCI |

**Writing rules**
- Our own words. No copied passages.
- Every factual claim has a source we opened. Anything marked [S] or "abstract only" in our research is opened first, or the article says how limited it is.
- Jokes target shops, never the reader, and never appear in the OCD hub.
- No promise of a cure, and no advice to start or stop a medicine.
- The pause tools are never suggested for OCD.

## Rules for the build

- **Privacy:** Cartnap does not record what you read. No read marks, history or "continue reading".
- **No pull in the OCD hub:** no streak, badge, notification or "read next".
- **Network:** Cartnap still loads nothing itself. Sources open in the browser, and the call button hands 14416 to the Phone app, which asks first.
- **Help line:** labelled as India's. Other countries need their own before the global launch.
- **Article files:** one file per article and language, so Hindi can follow. Labels and buttons stay in the String Catalog. This is an exception to "every string in a String Catalog".
- **Where it lives:** a small new module in `PauseKit`, so the share button does not carry the articles.
- **Reading time** is counted from the text at 200 words a minute and rounded up, not typed in.
- **Accessibility:** headings marked for VoiceOver, everything scrolls and wraps at the largest text, and the goat is hidden from VoiceOver.

## Checks

- Tests read every article file: title, sections, at least one `https` source, a checked date, and the right number per hub.
- Tests confirm that every OCD article and impulse article 8 show the doctor reminder and the help line, and that no other article does.
- Screen tests open both hubs, one article in each, and go back.
- Every screen in light, dark and the largest text.

## My calls, for you to check

- The tab is called **Learn**. The first designs had a later "Learned" tab for your own patterns. Two such similar names would confuse, so that one becomes **Patterns** when it is built.
- Only **14416** is shown. Official pages disagree on the longer number.
- The store listing does not mention OCD. Shopping stays the app's main purpose, as Apple requires.

## Before public launch

- A mental health professional reads the OCD articles and impulse article 8. The founder arranges this.
- Help line, clinic details and NHS and NICE pages are checked again.
