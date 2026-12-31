# iOS feasibility, architecture and launch requirements (1 January 2027)

**Verdict:** feasible on iOS as a local-first native app, with no server for v1. Three facts shape the plan:

1. **The shield can now open your app.** iOS 26.5 added `ShieldActionResponse.openParentalControlsApp`. Older advice saying this is impossible is out of date.
2. **Apple's licence limits scope and social features.** Under [Developer Program License §3.3.3(P)](https://developer.apple.com/support/terms/apple-developer-program-license-agreement/), Family Controls apps must have a *primary purpose* of parental controls or individual focus/"personal device usage management". Usage data may not go beyond the individual and their device, or be used for advertising.
3. **The entitlement has no published approval time.** Request it first.

Evidence tags: **[SDK]** = read in the local iOS 27.3 SDK, **[Apple]** = Apple docs, **[Forum]** and **[3rd]** = weaker.

## Feasibility

| Capability | Possible? | Limits | Source |
|---|---|---|---|
| Shield user-picked apps and websites, adult's own phone | Yes | Uses `.individual` authorization. Max 50 web domains. The user can always delete the app. | [Apple: domains](https://developer.apple.com/documentation/managedsettings/shieldsettings/webdomains-swift.property), [authorization](https://developer.apple.com/documentation/familycontrols/authorizationcenter/requestauthorization(for:)) |
| Custom shield screen | Partly | Icon, title, subtitle, colours, two buttons. iOS 26.4 adds a submenu of up to 3 choices. No text input, custom views or animation. | [Apple](https://developer.apple.com/documentation/managedsettingsui/shieldconfiguration), [SDK] |
| Shield button opens your app | Yes, iOS 26.5+ | Docs don't mention `.individual`. One developer using `.individual` ships it, and Duolingo appears to do the same. One report of a dead button on 27.2.1. | [Apple](https://developer.apple.com/documentation/managedsettings/shieldactionresponse/openparentalcontrolsapp), [3rd](https://www.marcustaylor.org/blog/ios-screen-time-timed-access), [Duolingo](https://github.com/rmsy/shipped/pull/213), [report](https://github.com/aymanmcgarry/pushup-unlock-ios) |
| Knowing which app or shop it was | No (outside the EU) | Opaque tokens only. Real names need an extra entitlement and work only for EU customers. | [Apple](https://developer.apple.com/documentation/familycontrols/authorizationstatus/approvedwithdataaccess) |
| Timed unlock, then re-lock | Yes | 15-minute minimum schedule, 20 activities. Shorter passes work through `warningTime`; exact timing isn't guaranteed. | [3rd](https://www.marcustaylor.org/blog/ios-screen-time-timed-access), [3rd](https://evocat.app/notes/screen-time-api/) |
| Background monitor extension | Yes, fragile | 6 MB memory limit; Apple has not committed to raising it. | [Forum](https://developer.apple.com/forums/thread/823431) |
| "When app is opened" Shortcuts automation | Yes, as a fallback | one sec's original method. The user must build it by hand. | [one sec](https://one-sec.app/blog/how-one-sec-works/), [3rd](https://github.com/leeohwang/Unreel/pull/6) |
| Share a product link into the app | Yes | Standard share extension. Not re-verified; test with Amazon and local shops. | none |
| Safari Web Extension | Yes, later | Safari only. | [Apple](https://developer.apple.com/documentation/safariservices/safari-web-extensions) |
| Control Center, Lock Screen, Action button | Yes | Good for "I'm tempted" quick capture. | [Apple](https://developer.apple.com/documentation/updates/widgetkit) |
| Live Activity countdown | Partly | 8 hours active, 12 on the Lock Screen. Use widgets and notifications for 24–72 hour waits. | [Apple](https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities) |
| Apple Watch blocking | No | Screen Time frameworks are unavailable on watchOS. A companion app is fine. | [SDK] |
| Apple Pay transaction automation | Unreliable | Fires after the purchase; developers report timeouts. | [Forum](https://developer.apple.com/forums/thread/765516) |
| FinanceKit | Not for v1 | US and UK only, Finance category, organisation account, separate entitlement. | [Apple](https://developer.apple.com/financekit/), [docs](https://developer.apple.com/documentation/financekit) |
| On-device AI coach | Yes, optional | iPhone 15 Pro or newer. About 4,096-token context. The model changes with OS updates. | [Apple](https://developer.apple.com/documentation/updates/foundationmodels), [devices](https://www.macrumors.com/2026/09/14/ios-27-compatible-iphones/) |
| Apple Private Cloud Compute (iOS 27) | Later | No API cost if in the Small Business Program with under 2M downloads. Needs an entitlement; daily limits are unpublished. | [Apple](https://developer.apple.com/private-cloud-compute/) |

## Recommended architecture

- **UI:** native Swift 6 and SwiftUI. Shield extensions must be small and native, so cross-platform UI saves little here.
- **Interception flow:**
  1. The shield appears.
  2. "Pause and think" opens the app.
  3. The user does a short reflection.
  4. They park the item or take a timed pass.
  5. The shield returns.
- **Targets:** app, shield configuration, shield action, activity monitor, widgets/Live Activity, share extension. Keep the monitor tiny: it should read a small App Group file, never open the database.
- **Shared core:** put rules, streaks, points and cooling-off logic in a plain Swift package with no Apple UI or storage imports. This is what keeps Android open.
- **Storage:** SwiftData behind a repository interface. If you sync, [CloudKit rules](https://developer.apple.com/documentation/swiftdata/syncing-model-data-across-a-persons-devices) apply: no unique constraints, optional relationships, and additive-only schema changes. Choose GRDB/SQLiteData instead if Android is certain soon.
- **Sync:** private CloudKit, opt-in. Keep Screen Time tokens and events on the device. Guideline 5.1.3 bars storing personal health information in iCloud, so avoid health-framed mood data in sync.
- **AI:** write a fixed question bank first, and let on-device AI only personalise it. The app must work fully without AI. Apple's [acceptable-use rules](https://developer.apple.com/apple-intelligence/acceptable-use-requirements-for-the-foundation-models-framework) prohibit interactions that create dependency or harm mental health.
- **Backend:** none in v1, and no account. If social features or Android arrive, [Supabase](https://supabase.com/pricing) is free to 50,000 monthly users (free projects pause after a week idle), then from $25/month.
- **Subscriptions:** StoreKit 2 directly. Consider [RevenueCat](https://www.revenuecat.com/pricing) when Android arrives: free below $2,500 monthly revenue, then 1%.
- **Analytics:** [TelemetryDeck](https://telemetrydeck.com/blog/pricing-update-2026/) (50,000 free events/month) or [PostHog](https://posthog.com/pricing) (1M free, EU hosting). Never send shield or usage events to either.

**Android later:** Screen Time API has no Android version, so interception must be rebuilt.
- Swift has had an [official Android SDK](https://www.swift.org/blog/swift-6.3-released/) since 6.3 (March 2026), and [Skip](https://skip.dev/blog/skip-is-free/) is now free and open source.
- Android blockers typically combine usage stats, overlays and AccessibilityService. Google requires [in-app disclosure, consent and a declaration video](https://support.google.com/googleplay/android-developer/answer/10964491).

## Minimum iOS version: 26.5

- [TelemetryDeck](https://telemetrydeck.com/survey/apple/iOS/minorSystemVersions/) puts 26.5 and later at about 89% (end of November 2026).
- Its sample may skew towards newer versions. [StatCounter](https://gs.statcounter.com/ios-version-market-share/mobile-/worldwide) shows about 68% across the versions it lists. Apple's last figure is [79% on iOS 26](https://developer.apple.com/support/app-store/) (June 2026), with nothing yet for iOS 27.
- iOS 27 supports the same iPhones as iOS 26, so few users are locked out by hardware.
- 26.5 gives you the open-app button and token refresh, and removes the notification workaround. If the device test fails, drop to 26.0 and use notifications.

## Risks and mitigations

1. **Entitlement delay.** Reports range from [one day to over a month](https://developer.apple.com/forums/thread/809190).
   - Apply in week one, for the app and each extension, as [Apple's docs](https://developer.apple.com/documentation/familycontrols/requesting-the-family-controls-entitlement) say. Approvals [may cover the whole team](https://developer.apple.com/forums/thread/828085).
   - Development works without it. If it stalls, file a code-level support ticket.
   - Build the wishlist, cooling-off and reflection features so they stand alone.
2. **Scope too broad.** An "all life decisions" app may fail the primary-purpose test. Lead with managing your own shopping apps, and add other decisions as a journal feature.
3. **Social features breach the licence.** No friend leaderboards or accountability partners fed by usage data. Self-reported wins look safer, but that is my reading; ask Apple. A [similar question](https://developer.apple.com/forums/thread/868348) is unanswered.
4. **Screen Time bugs.** Open reports include [iOS 27 clearing schedules](https://developer.apple.com/forums/thread/868023) and [12 more issues](https://developer.apple.com/forums/thread/862067), such as early limits and slow shield buttons. Re-check shields on every launch, show "protection on/off" clearly, and never break a streak because of a system fault.
5. **Paywalling the block.** Guideline 4.10 names Screen Time APIs as something you may not monetise. I found no rejection for this, but keep basic blocking free and charge for programmes, insights and customisation.
6. **Hiding apps.** Using `blockedApplications` has [caused a rejection](https://developer.apple.com/forums/thread/776058). Use shields only.
7. **False entitlement flags** at review [have been reported](https://developer.apple.com/forums/thread/858509) even after approval. Submit early and leave a buffer.

## Privacy law (not legal advice)

- **GDPR:** EU courts treat data that *implies* health as sensitive ([Lindenapotheke](https://curia.europa.eu/jcms/upload/docs/application/pdf/2024-10/cp240159en.pdf)).
- **Washington State:** the law [explicitly covers inferences](https://app.leg.wa.gov/RCW/default.aspx?cite=19.373.010) drawn from non-health data.
- **US FTC:** it reportedly [narrowed its health-app breach position](https://ebglaw.com/health-law-advisor/ftc-reverses-course-on-health-app-privacy) in September 2026 (one law-firm source). Deception rules still apply.
- **South Africa:** health data is special personal information under POPIA. The [March 2026 health regulations](https://www.eversheds-sutherland.com/en/united-states/insights/new-popia-regulations-processing-of-health-information) target insurers, employers and similar bodies.

Local-first avoids most server-breach, cross-border transfer and account-deletion work. It does not remove the need for a privacy policy, accurate privacy labels, or careful wording. Avoid "addiction", "treatment" and "therapy".

## Launch checklist

- [ ] Developer account, then the Family Controls distribution request
- [ ] Device tests: open-app button, re-lock, reboot, iOS update, revoked permission
- [ ] Build with the iOS 26 SDK or later; [iOS 27 SDK from April 2027](https://developer.apple.com/news/?id=k1mtkt1k). Your Xcode 27.3 qualifies.
- [ ] Privacy policy, privacy labels and privacy manifest, including third-party SDKs
- [ ] [Age rating](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions): wellness topics suggest 9+. Avoid loot boxes, which also mean 16+ in Australia.
- [ ] [EU trader status](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-compliance-information): a trader's address or P.O. box, phone and email are shown publicly
- [ ] [Small Business Program](https://developer.apple.com/app-store/small-business-program/) enrolment for 15% commission
- [ ] Clear subscription terms and restore purchases (3.1.1, 3.1.2)
- [ ] Notifications optional, nothing sensitive in them, separate opt-in for marketing (4.5.4)
- [ ] In-app account deletion, only if accounts are added
- [ ] Named consent before sending data to any third-party AI (5.1.2(i))
- [ ] US age-assurance laws (Texas, Utah, Louisiana): check current status
- [ ] Review notes and a demo video explaining the Screen Time use

**US external payment links** are allowed with no commission today, but the Supreme Court hears Apple's appeal on [11 January 2027](https://9to5mac.com/2026/11/02/scotus-sets-hearing-date-for-apples-appeal-in-epic-games-case/). Launch with in-app purchase only.

**Quality targets**
- First frame within 400 ms ([Apple's 2019 session](https://developer.apple.com/videos/play/wwdc2019/423/), still the only figure I found).
- Monitor hangs, crashes and battery with [MetricKit](https://developer.apple.com/documentation/updates/metrickit). The new `MetricManager` is iOS 27 only.
- Support Dynamic Type, VoiceOver, Reduce Motion and contrast from the start. [Accessibility labels](https://developer.apple.com/help/app-store-connect/manage-app-accessibility/overview-of-accessibility-nutrition-labels) are voluntary now and will become mandatory; no date is set.

## What I could not verify

- Whether `openParentalControlsApp` is officially supported for `.individual`. **Test this on a real iPhone before design is finalised.**
- Any official Family Controls approval time.
- How App Review applies 4.10 to paid blockers.
- Which cards or online purchases trigger the Transaction automation.
- Firebase, Flutter, React Native and Kotlin Multiplatform (not researched), and app-size guidance.
- The forum, law-firm and third-party claims above, which I did not confirm independently.
