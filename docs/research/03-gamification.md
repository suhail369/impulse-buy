# Duolingo hooks and ethical gamification (1 January 2027)

**Bottom line:** gamify showing up and being honest, not resisting. A quiet day, a pause and a logged slip should all earn the same. That handles the "non-event" problem, fake urges and shame after a slip together.

*Labels: [A] = abstract only, [S] = search summary only. Everything else I opened.*

## 1. Evidence

**Duolingo**
- **Q3 2026:** 64.9M DAU (+29%), 153.1M MAU (+13%), 13.1M paid (+14%), revenue $309M. [SEC letter](https://www.sec.gov/Archives/edgar/data/0001562088/000162828026069474/q3fy26duolingo9-30x26share.htm)
- **Growth model:** current-user retention (CURR) moved DAU 5x more than the next-best lever.
  - CURR rose 21% and DAU 4.5x over four years. Leaderboards added 17% learning time.
  - A copied "moves counter" did nothing, and referrals added only 3% new users. [Mazal](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- **Streak split from daily goal:** D14 retention +3.3%, DAU +1%. [Source](https://blog.duolingo.com/improving-the-streak)
- **Other streak tests:**
  - Two freezes instead of one: DAU +0.38%. [Source](https://blog.duolingo.com/how-duolingo-streak-builds-habit)
  - Streak wager: D7 +14%. Weekend amulet: 4% more likely to return a week later (2017). [Source](https://blog.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals)
  - Changing "Continue" to "Commit to my goal" significantly improved retention; no figure given. [Source](https://www.lennysnewsletter.com/p/behind-the-product-duolingo-streaks)
- **Friend Streak:** users with one are 22% more likely to finish the daily lesson (correlational). [Source](https://blog.duolingo.com/product-lessons-friend-streak/)
- **Widget:** "far better retention" after controlling for commitment; no figure given. Streak length plus at-risk status was enough. [Source](https://blog.duolingo.com/widget-feature)
- **Notification bandit:** DAU +0.5%, new-user D1 +2.2% and D7 +2.0%. Recently used messages are penalised, with a 15-day half-life. [KDD paper](https://research.duolingo.com/papers/yancey.kdd20.pdf)
- **Onboarding:** delaying sign-up raised DAU about 20%. [First Round](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker)
- **Hearts to Energy:** beginners were twice as likely to run out of hearts mid-lesson. [Source](https://blog.duolingo.com/duolingo-energy/) Management says Energy raised DAU, time spent and bookings, without effect sizes. [Q2 2025 call](https://fool.com/earnings/call-transcripts/2025/08/06/duolingo-duol-q2-2025-earnings-call-transcript)

**Does gamification work?** Modestly, and it fades.
- **Learning:** g = .49 cognitive, .36 motivational, .25 behavioural. [Sailer & Homner](https://link.springer.com/article/10.1007/s10648-019-09498-w) [A]
- **Health:** 59% of effects positive, 41% mixed or neutral. Rewards featured in 16 of 19 studies, and none measured intrinsic motivation. [Johnson](https://pmc.ncbi.nlm.nih.gov/articles/PMC6096297)
- **Physical activity:** g = .42 overall, .23 against active controls, .15 about 14 weeks after the intervention ended. [Mazeas](https://www.jmir.org/2022/1/e26779/) [A]
- **Novelty:** the effect declines after about 4 weeks and partly recovers at weeks 6–10. [Rodrigues](https://link.springer.com/article/10.1186/s41239-021-00314-6) [A]
- **Context:** results depend heavily on setting and users (Hamari 2014) [S].
- **Rewards and motivation:** engagement-contingent rewards undermine intrinsic motivation (d = -0.40), while positive feedback raises it (+0.33). [Deci](https://pubmed.ncbi.nlm.nih.gov/10589297/) [A] So favour informative feedback over points.

**Streak harms**
- Highlighting a broken streak lowers engagement. The effect is worse when people blame themselves and weaker when repair is possible. [Silverman & Barasch](https://udspace.udel.edu/items/42ce576b-8e1f-429a-8541-e29e48dbcfbb) [A]
- "Get back on track" messages typically failed. Barasch suggests offering a new goal instead. [Source](https://www.colorado.edu/business/news/2023/04/20/research-streaks-marketing-tech-barasch)
- Goals with two "emergency skips" a week had a 55% rebound rate after a miss. A strict 7-day goal had 37% and a 5-day goal 44%. [UCLA](https://anderson-review.ucla.edu/emergency-reserves/)
- Duolingo users report league stress, guilt and XP farming. [Study](https://arxiv.org/abs/2203.16175)
- In a two-week Habitica study, all 45 users had some counterproductive effects, such as being punished in productive periods. [Source](https://epub.ub.uni-muenchen.de/77668) [A]

**How quit-type apps handle non-events**
- **I Am Sober:** a morning pledge and evening review give a daily action without an urge. [App Store](https://apps.apple.com/us/app/i-am-sober-sobriety-counter/id672904239) Resets keep [past history](https://iamsober.com/en/site/faq), and [gaps between relapses](https://iamsober.com/en/blog/relapse-and-recovery) show progress.
- **one sec:** target-app openings fell 57% over 6 weeks (280 completers of 719 recruited).
  - The *option to dismiss* was the strongest feature. A deliberation message alone did not work.
  - Dismissals fell from 43% to 32–34%. [PNAS](https://pmc.ncbi.nlm.nih.gov/articles/PMC9974409)
- **Forest:** a growing tree makes abstaining visible, and leaving kills it. It claims 60M+ users and 2M+ real trees. [Source](https://forestapp.cc/llms-full.txt)
- **Opal:** its streak counts focus sessions, and the founder calls it the year's biggest retention win. [Source](https://www.betterlaunch.co/playbooks/episodes/kenneth-schlenker-opal-billion-user)
- **Smoke Free:** offering the app showed no detectable benefit (6.8% vs 7.0% abstinent), and only 25% took it up. Avoid efficacy claims. [Trial](https://www.jmir.org/2024/1/e50963)
- **Quittr:** pairs a panic button and streak reset with an 80%-off countdown paywall. [Teardown](https://screensdesign.com/apps/quittr-quit-porn-now/) A Firebase misconfiguration exposed users' confessions. [404 Media](https://404media.co/multiple-hackers-warned-anti-porn-app-quittr-about-security-issue-for-months)

**Character and tone: Finch**
- Revenue estimates are about $1M/month ([Adapty](https://adapty.io/paywall-library/finch/)). Estimated D1/D7 is 54%/37% ([Deconstructor of Fun](https://www.deconstructoroffun.com/blog/x0hd2ssr80y5n7gv0w967pg7hwd7tl)).
- It offers skip, snooze, pause and streak repair. [Teardown](https://screensdesign.com/apps/finch-self-care-pet/)
- Its co-founder says a goals-first home improved next-day return, while standalone exercises reduced it because they were a "dead end." Quizzes often left people feeling worse. [2026 AMA](https://app.notion.com/p/Finch-Founder-AMA-Recording-Transcript-July-17th-2026-3a0578a0b48e806c949eec5b1c90d544)

**Slips:** blaming a lapse on weak character makes full relapse likelier. Treating it as a learning error helps. [Marlatt review](https://pmc.ncbi.nlm.nih.gov/articles/PMC6760427)

**Ethical limits**
- The FTC lists baseless countdowns, false low stock, confirm-shaming and nagging as dark patterns. [Report](https://www.ftc.gov/system/files/ftc_gov/pdf/P214800%20Dark%20Patterns%20Report%209.14.2022%20-%20FINAL.pdf)
- Apple requires odds disclosure for paid random items. [Guideline 3.1.1](https://developer.apple.com/app-store/review/guidelines/)
- Loot-box spending correlates with problem gambling (r ≈ .26–.27) [S].

**Frameworks (my reading, no sources opened)**
- **Fogg:** make the pause easier than the purchase.
- **Hook:** the urge is the internal trigger, and personal trigger data is the investment.
- **SDT:** protect autonomy; never forbid a purchase.
- **Octalysis:** use ownership and meaning, and limit loss and scarcity.

## 2. Translation table (verdicts are proposals)

| Duolingo mechanic | Pause-app translation | Risk | Verdict |
|---|---|---|---|
| Streak | Days you showed up, slips included | Becomes the goal itself | Adapt |
| Streak freeze | Two automatic rest days a week | Too much slack | Use, never sell |
| Streak wager | Self-chosen 7-day commitment, no stake | Feels like gambling | Refuse the stake |
| XP | Informative feedback, small flat growth | Overjustification, farming | Adapt |
| Leagues | None on urges or money saved | Lying, shame | Refuse |
| Hearts/Energy | None; never block help after a slip | Punishes need | Refuse |
| Quests | Weekly learning quest ("spot your trigger") | Chores | Adapt |
| Friend streak | One opt-in buddy who sees check-ins only | Exposure | Adapt, after v1 |
| Widget | Character state plus one-tap Pause | Guilt imagery | Use |
| Notification bandit | One reminder at a chosen time, rotating copy | Nagging | Adapt |
| Delayed sign-up | First pause before any account | Low | Use |
| Goal commitment | "I'm committing to…" | Low | Use |
| Guilt-tripping mascot | Calm companion that never suffers or dies | Shame | Refuse guilt |
| Gem shop | Growth unlocks with time, not purchase | Rehearses impulse buying | Refuse |

## 3. Proposed design

**Core loop**
1. **Trigger:** the urge itself, reached by widget or share sheet, plus one evening reminder.
2. **Action:** a pause of about 10 seconds. Add the item and price, then choose a prominent "Let it go" or "Hold 24h." Don't rely on a "why do you want this?" prompt alone.
3. **Reward:** the character settles now. When the hold ends, the user sees whether the want survived.
4. **Investment:** a hold list, personal reasons and a trigger map that sharpens later prompts.

For other rash decisions, use the same loop with "Send," "Quit" or "Say yes" in place of an item.

**Daily ritual (about 40 seconds, evening)**
1. Tap one: *quiet day / I paused / I slipped* (5s).
2. Resolve any finished hold: *still want it?* (15s).
3. Flag tomorrow's risk and pick an if-then plan (15s).
4. See one personal insight (5s).

**Streak definition**
- A day counts with one check-in or one pause. Quiet days and logged slips count fully.
- Two rest days a week apply automatically.
- Always show lifetime days beside the streak.
- After a break, never lead with the loss. Show the total and offer a fresh 7-day goal.

**Slip mechanic**
- Logging a slip keeps the streak and earns the same as any check-in.
- Ask what happened, what set it off and what to try next time. Offer return or cancel help if it was a purchase.
- Show the gap between slips growing, not a counter at zero.
- "Bought it on purpose after waiting" is a success, not a slip.

**Anti-farming rule**
- One flat reward per day, whatever the answer. Extra pauses are always available but earn nothing.
- Rewards never depend on the number of urges, prices or money saved.
- Money kept is an estimate, counted only after the hold ends and the user confirms they didn't buy.

**Variable rewards:** vary the content (insights, character moments). Never make it purchasable, near-miss or time-limited.

**Paywall:** no countdowns or one-time offers. Same price tomorrow, a "sleep on it" button, a pre-renewal reminder, and the pause always free.

**North star:** weekly users with four or more check-ins or one resolved hold. Raw opens reward the wrong thing.

## 4. Benchmarks

| Metric | Figure |
|---|---|
| Health & Fitness D1/D7/D30 | [~20% / 8% / 3–4%](https://phiture.com/mobilegrowthstack/managing-retention-rate-benchmarks-and-expectations/) (blended sources) |
| Finance D1/D7/D30, 2025 | [12% / 6% / 2%](https://a.storyblok.com/f/47007/x/8e101e06f9/mobile-app-trends-2026.pdf) (Adjust) |
| H&F download-to-trial, trial-to-paid | [6.9%, 37.7%](https://www.revenuecat.com/state-of-subscription-apps-2026/) |
| H&F download-to-paid, D35 | 2.9% (top quartile above 6.2%) |
| H&F median price | $4.99/week, $9.99/month, ~$39.94/year |
| Year-1 retention, all categories | Annual 28%, monthly 8%, weekly 1.2% |
| Trial length | [17–32 days: 42.5% convert; under 4 days: 25.5%](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026) (correlational) |

Unlinked rows are from the RevenueCat report.

- **Paywall trade-off:** hard paywalls earn more per install by day 60 ($3.09 vs $0.38), with near-identical year-1 retention. Opal went the other way: paid conversion fell from 20% to 9%, while ARR grew from $5M to $10M. [Source](https://www.revenuecat.com/blog/growth/kenneth-schlenker-sub-club-podcast-2026)
- **Proposed targets:** D1 30%, D7 15%, D30 7%, trial-to-paid 35%+.

## 5. Not verified

- **No direct test found** of streak resets versus cumulative counters in quit apps, or of rewarding honest slip logging. Both are inferences to A/B test.
- **24-hour hold:** I didn't verify evidence for this specific length. Waiting-period research (Imas et al.) is supportive but [S].
- **Finch:** all numbers are third-party estimates and they conflict. I found no founder statement on punishment-free design.
- **Opal:** its claim to match Duolingo's early retention comes from the founder.
- **RevenueCat:** its blog calls 10.7% (hard paywall) vs 2.1% (freemium) "trial-to-paid." That clashes with the 37.7% above and is probably download-to-paid.
- **Not covered:** Fabulous, AppsFlyer's original data (report page unavailable), and Duolingo's quests.
