#if DEBUG
import Foundation
import PauseCore
import PauseStore

/// Launch arguments such as `-uitest-pause 0` arrive as settings. None of this is in the released app.
extension AppServices {
    mutating func applyTestArguments(_ arguments: UserDefaults) {
        if let kind = arguments.string(forKey: "uitest-store") {
            let memory: (any DecisionStore)? = try? SwiftDataDecisionStore.open(at: nil)
            store = kind == "memory" ? memory ?? UnavailableStore() : UnavailableStore()
            inbox = Inbox(folder: .temporaryDirectory.appending(path: UUID().uuidString))
            settings = UserDefaults(suiteName: UUID().uuidString) ?? .standard
            reminderCenter = NoReminders()
        }
        if let seconds = arguments.string(forKey: "uitest-pause").flatMap(Double.init) { pauseSeconds = seconds }
        if let start = arguments.string(forKey: "uitest-now").flatMap({ try? Date($0, strategy: .iso8601) }) {
            let launch = Date()
            now = { start.addingTimeInterval(Date().timeIntervalSince(launch)) }
        }
        if let item = arguments.string(forKey: "uitest-item") { firstDraft = CaptureParser.draft(texts: [item], links: []) }
        firstStep = arguments.string(forKey: "uitest-step")
        seed = arguments.string(forKey: "uitest-seed")
        startsInCapture = arguments.string(forKey: "uitest-screen") == "capture"
    }

    func addTestItems() async {
        guard let seed else { return }
        var items = [("Running shoes", 2_799, -1.0)]
        if seed == "full" { items += [("Denim jacket", 1_899, 9), ("Headphones", 4_999, 71), ("Photography course", 12_000, 47)] }
        for (index, item) in items.enumerated() {
            let id = UUID(uuidString: "00000000-0000-0000-0000-00000000000\(index)")!
            let end = now().addingTimeInterval(item.2 * 3_600)
            guard (try? await store.all().contains { $0.id == id }) == false else { continue }
            try? await store.save(Decision(
                id: id, title: item.0, price: .rupees(item.1), createdAt: end.addingTimeInterval(-86_400), holdEndsAt: end,
                wantBefore: 6, updatedAt: end.addingTimeInterval(-86_400)
            ))
        }
    }

    @MainActor func skipAhead(_ flow: CaptureFlow) async {
        switch firstStep {
        case "hold": await flow.hold()
        case "reflected":
            await flow.hold()
            await flow.finishReflecting()
        case "skip": await flow.skip()
        default: break
        }
    }
}

/// Keeps tests away from the phone's real reminders.
private struct NoReminders: ReminderCenter {
    func isAllowed() async -> Bool { false }
    func askPermission() async -> Bool { false }
    func pendingIDs() async -> Set<String> { [] }
    func add(id: String, title: String, body: String, after: TimeInterval) async throws {}
    func remove(ids: Set<String>) async {}
}
#endif
