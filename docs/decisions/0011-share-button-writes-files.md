# 0011: The share button writes files, not to the database

**Date:** 1 January 2027. **Status:** accepted.

**Decision:** the share button saves each item as one small file in a folder it shares with the app. The app imports those files whenever it opens or comes back to the front. Only the app opens the database.

**Why:** iOS can shut down an app that still holds a shared database file when it goes to the background. Losing an item at that moment would break the one promise the app makes. A file per item cannot block the others: a damaged one is moved aside and the rest still arrive.

**Changes the approved design,** which had the share button write to the database.

**Cost:** an item shared from a shop shows up in Cartnap only once Cartnap is opened. Its reminder does not wait for that, because the share button sets it directly once reminders are allowed.

**Also shared through that folder:** photos, and your own hold amounts, so a shared item waits as long as one added in the app.
