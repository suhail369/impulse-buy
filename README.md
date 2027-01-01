# Cartnap

An iOS app that helps people pause before impulse purchases and other rash decisions.

> Buy it on purpose, or not at all.

**Status:** the Phase 2 app is built and runs on the iOS simulator. [Checks on a real iPhone](docs/iphone-checks.md) are still to do. A [Learn tab](docs/superpowers/specs/2027-01-01-learn-tab-design.md) with short articles is designed but not built. It is not in the App Store.

![Screens of the Phase 2 app](docs/design/phase-2-screens.png)

## How it works

1. **Catch** the urge with the share button, a photo or the "I’m tempted" button. A widget and a pause screen over shopping apps come later.
2. **Pause** for a few seconds, then skip it or hold it.
3. **Decide later,** once the urge has cooled. Buying on purpose counts as a success.
4. **Learn** from what you regretted, so the next pause fits you better. This comes in Phase 3.

The app rewards showing up and being honest, not resisting. Data stays on the phone.

## Run it

You need Xcode 27.3 or newer. Nothing else is installed.

1. Open `Cartnap.xcodeproj`, pick an iPhone simulator and press Run.
2. To run it on your own iPhone, follow [iPhone checks](docs/iphone-checks.md).

Tests: `swift test --package-path Packages/PauseKit` for the rules and storage, and Product > Test in Xcode for the screens.

## Where things are

| Path | What it holds |
|---|---|
| `App`, `ShareExtension` | The app and its share button |
| `Packages/PauseKit` | Rules (`PauseCore`) and storage (`PauseStore`) |
| `Packages/PauseUI` | Colours, goat and the screens both of them use |
| [docs/LOG.md](docs/LOG.md) | Dated journal: done, learned, corrected, next |
| [Design](docs/superpowers/specs/2027-01-01-impulse-pause-design.md) | Product, architecture, phases, risks |
| [docs/research](docs/research/) | Seven research reports with sources and what could not be verified |
| [docs/decisions](docs/decisions/) | Each decision and its reason |
| [docs/design](docs/design/) | Pictures of the designs |
| [spikes](spikes/) | Throwaway technical tests, not part of the app |

This is not medical advice or treatment. In India, Tele MANAS (14416) offers free mental health support 24 hours a day.
