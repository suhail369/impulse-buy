# 0006: Minimum iOS 26.5

**Date:** 1 January 2027. **Status:** accepted, pending a device test.

**Decision:** support iOS 26.5 and later.

**Why:** 26.5 adds a blocker button that can open our app (`openParentalControlsApp`, confirmed in the iOS 27.3 SDK). About 74% of iPhones in India are on 26.5 or later.

**Fallback:** if it fails for an adult managing their own phone, drop to 26.0 and use a notification.
