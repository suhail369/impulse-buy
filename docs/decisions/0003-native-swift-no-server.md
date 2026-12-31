# 0003: Native Swift, data on the phone, no server

**Date:** 1 January 2027. **Status:** accepted.

**Decision:** Swift 6, SwiftUI and SwiftData. No account and no server in version one. Rules live in `PauseCore`, which imports no Apple UI or storage code.

**Why:** the blocker, widgets and share button must be native anyway. No server means less privacy risk and less to run. Keeping rules separate leaves Android possible.

**Cost:** no sync between devices at first, and Android needs its own interception code.
