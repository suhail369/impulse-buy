import PauseCore
import PauseUI
import SwiftUI

/// Everything on hold: what is ready to decide, then what is still cooling off.
struct TodayView: View {
    let model: AppModel
    let onTempted: () -> Void

    @State private var deciding: Decision?
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        NavigationStack {
            FillingScreen(background: Theme.page) {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    if model.loadFailed { loadFailedNote }
                    if model.offersReminders { RemindersOffer(model: model) }
                    if !model.ready.isEmpty { readySection }
                    if !model.cooling.isEmpty { coolingSection }
                    if isEmpty {
                        Text("See something you want? Tap I’m tempted, or share it to Cartnap from a shop app.")
                            .font(.body)
                            .foregroundStyle(Theme.inkMuted)
                    }
                    Spacer(minLength: 0)
                }
                .foregroundStyle(Theme.ink)
            } pinned: {
                PrimaryButton(Text("I’m tempted"), action: onTempted).padding(.vertical, 8)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $deciding) { decision in
                DecideScreen(model: model, decision: decision) { deciding = nil }
            }
        }
        .tint(Theme.ink)
    }

    private var isEmpty: Bool {
        model.ready.isEmpty && model.cooling.isEmpty && !model.loadFailed
    }

    private var header: some View {
        HStack(alignment: .bottom, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                headline
                    .cartnapText(.title)
                    .accessibilityAddTraits(.isHeader)
                if !model.ready.isEmpty, !model.cooling.isEmpty { coolingCount.font(.body) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 24)
            if !textSize.isAccessibilitySize {
                GoatView(.proud).frame(width: 132)
            }
        }
        .padding(.horizontal, 24)
        .background(alignment: .bottom) {
            // Runs far above the screen, so pulling the list down never shows a gap.
            UnevenRoundedRectangle(bottomLeadingRadius: 32, bottomTrailingRadius: 32)
                .fill(Theme.field)
                .padding(.top, -800)
        }
        .padding(.horizontal, -24)
    }

    @ViewBuilder private var headline: some View {
        if !model.ready.isEmpty {
            Text("\(model.ready.count) ready to decide")
        } else if !model.cooling.isEmpty {
            coolingCount
        } else {
            Text("Nothing on hold")
        }
    }

    private var coolingCount: Text { Text("\(model.cooling.count) cooling off") }

    private var loadFailedNote: some View {
        Text("I can’t open your list. Close Cartnap and open it again.")
            .font(.body.weight(.semibold))
    }

    private var readySection: some View {
        section(Text("Ready to decide")) {
            ForEach(model.ready) { decision in
                Button { deciding = decision } label: {
                    StoredPhoto(file: model.photoFile(of: decision)) { photo in
                        ItemCard(decision, detail: readyDetail(decision), photo: photo) {
                            Text("Decide").font(.body.weight(.semibold)).padding(.trailing, 8)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text("\(decision.displayTitle), \(readyDetail(decision))"))
                .accessibilityHint(Text("Opens your decision"))
            }
        }
    }

    private func readyDetail(_ decision: Decision) -> Text {
        if let price = decision.price { Text("\(price.formatted), ready now") } else { Text("Ready now") }
    }

    private var coolingSection: some View {
        section(Text("Cooling off")) {
            ForEach(model.cooling) { decision in
                StoredPhoto(file: model.photoFile(of: decision)) { photo in
                    ItemCard(decision, photo: photo) {
                        Text(AppModel.timeLeft(until: decision.holdEndsAt, now: model.checkedAt))
                            .font(.body.weight(.semibold))
                            .padding(.trailing, 8)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func section(_ title: Text, @ViewBuilder rows: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            title
                .cartnapText(.heading)
                .accessibilityAddTraits(.isHeader)
            rows()
        }
    }
}

/// Asked once, after the first hold, when the reason for it is obvious.
private struct RemindersOffer: View {
    let model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Want a nudge when it’s ready?")
                .cartnapText(.heading)
                .accessibilityAddTraits(.isHeader)
            Text("The reminder never says what the item is.").font(.body)
            PrimaryButton(Text("Yes, remind me")) { Task { await model.acceptReminders() } }
            PlainButton(Text("Not now")) { model.declineReminders() }
        }
        .padding(16)
        .background(Theme.fieldSoft, in: RoundedRectangle(cornerRadius: Theme.cardCorner))
    }
}
