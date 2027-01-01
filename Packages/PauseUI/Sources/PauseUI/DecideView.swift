import PauseCore
import SwiftUI

/// The final answer: let it go, or buy it on purpose. Neither one is wrong.
public struct DecideView: View {
    private let title: Text
    private let decision: Decision
    private let photo: Image?
    private let wantNow: Binding<Int?>?
    private let saveFailed: Bool
    private let onDecide: (DecisionState) -> Void

    /// Pass `wantNow` to ask how much they want it after waiting.
    public init(
        title: Text, decision: Decision, photo: Image? = nil, wantNow: Binding<Int?>? = nil, saveFailed: Bool,
        onDecide: @escaping (DecisionState) -> Void
    ) {
        self.title = title
        self.decision = decision
        self.photo = photo
        self.wantNow = wantNow
        self.saveFailed = saveFailed
        self.onDecide = onDecide
    }

    public var body: some View {
        FillingScreen(background: Theme.page) {
            VStack(spacing: 20) {
                Group {
                    GoatBadge(.proud)
                    title
                        .cartnapText(.title)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    ItemCard(decision, photo: photo)
                        .accessibilityElement(children: .combine)
                    if let wantNow {
                        VStack(spacing: 12) {
                            WantScale(label: Text("How much do you want it?", bundle: .module), value: wantNow, earlier: decision.wantBefore)
                            if let before = decision.wantBefore {
                                Text("When you held it, you said \(before)", bundle: .module)
                                    .font(.subheadline)
                                    .foregroundStyle(Theme.inkMuted)
                                    .multilineTextAlignment(.center)
                            }
                        }
                    }
                }
                .keepsFullHeight()
                Spacer(minLength: 0)
                VStack(spacing: 12) {
                    if saveFailed { SaveFailedNote() }
                    Text("Both answers are fine", bundle: .module)
                        .font(.subheadline)
                        .foregroundStyle(Theme.inkMuted)
                        .multilineTextAlignment(.center)
                    PrimaryButton(Text("Let it go", bundle: .module)) { onDecide(.letGo) }
                    SecondaryButton(Text("Buy it on purpose", bundle: .module)) { onDecide(.boughtOnPurpose) }
                }
                .keepsFullHeight()
            }
            .foregroundStyle(Theme.ink)
        }
    }
}

/// What the goat says once something is settled.
public struct FinishedView: View {
    private let decision: Decision
    private let note: Text?
    private let onClose: () -> Void

    public init(decision: Decision, note: Text? = nil, onClose: @escaping () -> Void) {
        self.decision = decision
        self.note = note
        self.onClose = onClose
    }

    public var body: some View {
        FillingScreen(background: Theme.field) {
            VStack(spacing: 16) {
                Spacer(minLength: 0)
                GoatView(mood).frame(maxWidth: 260)
                Group {
                    message
                        .cartnapText(.title)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    if decision.state == .holding {
                        Text("You decide on \(decision.holdEndsAt.dayAndTime(from: decision.createdAt))", bundle: .module)
                            .multilineTextAlignment(.center)
                    }
                    note?.multilineTextAlignment(.center)
                }
                .keepsFullHeight()
                Spacer(minLength: 0)
                PrimaryButton(Text("Done", bundle: .module), action: onClose)
            }
            .font(.body)
            .foregroundStyle(Theme.ink)
        }
    }

    private var mood: GoatMood {
        switch decision.state {
        case .holding: .calm
        case .skipped, .letGo: .chewing
        case .boughtAnyway: .kind
        case .boughtOnPurpose: .proud
        }
    }

    private var message: Text {
        switch decision.state {
        case .holding: Text("It’s on hold", bundle: .module)
        case .skipped, .letGo: Text("Gone. I ate the tag.", bundle: .module)
        case .boughtAnyway: Text("Noted. Thanks for being straight with me.", bundle: .module)
        case .boughtOnPurpose: Text("Bought on purpose. Enjoy it.", bundle: .module)
        }
    }
}
