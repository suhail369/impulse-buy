import PauseCore
import PauseStore
import PauseUI
import SwiftUI

/// Settings: the prices at which something waits longer, and reminders.
struct HoldAmountsView: View {
    private enum Amount: CaseIterable {
        case medium, large, huge

        var name: Text {
            switch self {
            case .medium: Text("24 hours from")
            case .large: Text("72 hours from")
            case .huge: Text("7 days above")
            }
        }

        var part: WritableKeyPath<HoldPolicy, Money> {
            switch self {
            case .medium: \.mediumFrom
            case .large: \.largeFrom
            case .huge: \.hugeAbove
            }
        }
    }

    private enum Problem {
        case wrongOrder, notSaved
    }

    let file: PolicyFile
    let model: AppModel

    @State private var texts: [Amount: String] = [:]
    @State private var problem: Problem?
    @FocusState private var editing: Amount?

    var body: some View {
        FillingScreen(background: Theme.page) {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("How long things wait")
                        .cartnapText(.title)
                        .accessibilityAddTraits(.isHeader)
                    Text("Changes apply to new items. Anything already on hold keeps its wait.")
                        .font(.body)
                        .foregroundStyle(Theme.inkMuted)
                }
                ForEach(Amount.allCases, id: \.self, content: row)
                switch problem {
                case .wrongOrder:
                    Text("Each amount must be higher than the one before.").font(.body.weight(.semibold))
                case .notSaved:
                    SaveFailedNote()
                case nil:
                    EmptyView()
                }
                RemindersSetting(model: model)
            }
            .keepsFullHeight()
            .padding(.top, 24)
            .foregroundStyle(Theme.ink)
        } pinned: {
            if editing != nil { PrimaryButton(Text("Save")) { editing = nil }.padding(.vertical, 8) }
        }
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: editing) { old, new in
            if old != nil { save() }
            // Commas would end up in the wrong place as digits are added or removed.
            if let new { texts[new]?.removeAll { $0 == "," } }
        }
        .onAppear(perform: showSaved)
    }

    private func row(_ amount: Amount) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            amount.name
                .font(.subheadline.weight(.medium))
                .accessibilityHidden(true)
            HStack(spacing: 6) {
                Text(verbatim: "₹").accessibilityHidden(true)
                TextField(text: Binding { texts[amount] ?? "" } set: { texts[amount] = $0 }, prompt: Text(verbatim: "")) { amount.name }
                    .keyboardType(.numberPad)
                    .focused($editing, equals: amount)
                    .accessibilityLabel(amount.name)
            }
            .font(.body)
            .fieldBox(isFocused: editing == amount)
            .onTapGesture { editing = amount }
        }
    }

    private func showSaved() {
        problem = nil
        let policy = file.load()
        for amount in Amount.allCases {
            texts[amount] = policy[keyPath: amount.part].formatted.filter { $0 != "₹" }
        }
    }

    /// Saves only when all three make sense together. Until then the old amounts stay in use.
    private func save() {
        var policy = file.load()
        for amount in Amount.allCases {
            guard let price = PriceParser.typed(texts[amount] ?? "") else { return show(.wrongOrder) }
            policy[keyPath: amount.part] = price
        }
        do {
            try file.save(policy)
            if editing == nil { showSaved() } else { problem = nil }
        } catch is PolicyFile.WrongOrder {
            show(.wrongOrder)
        } catch {
            show(.notSaved)
        }
    }

    private func show(_ problem: Problem) {
        self.problem = problem
        if problem == .wrongOrder {
            AccessibilityNotification.Announcement(String(localized: "Each amount must be higher than the one before.")).post()
        }
    }
}

/// iOS asks only once. After that, its own Settings are the only place to change the answer.
private struct RemindersSetting: View {
    let model: AppModel
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Reminders")
                .cartnapText(.heading)
                .accessibilityAddTraits(.isHeader)
            switch model.reminderPermission {
            case .notAsked:
                Text("Get a nudge when something is ready to decide. It never says what the item is.")
                SecondaryButton(Text("Turn on reminders")) { Task { await model.acceptReminders() } }
            case .allowed:
                Text("Reminders are on.")
                openSettings
            case .denied:
                Text("Reminders are off.")
                openSettings
            }
        }
        .font(.body)
    }

    private var openSettings: some View {
        SecondaryButton(Text("Change in iPhone Settings")) {
            if let settings = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(settings) }
        }
    }
}
