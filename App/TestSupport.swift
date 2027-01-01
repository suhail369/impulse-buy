#if DEBUG
import Foundation
import PauseCore
import PauseStore
import SwiftUI

/// Launch arguments such as `-uitest-pause 0` arrive as settings. None of this is in the released app.
extension AppServices {
    mutating func applyTestArguments(_ arguments: UserDefaults) {
        if let kind = arguments.string(forKey: "uitest-store") {
            let memory: (any DecisionStore)? = try? SwiftDataDecisionStore.open(at: nil)
            store = kind == "memory" ? memory ?? UnavailableStore() : UnavailableStore()
            if arguments.string(forKey: "uitest-inbox") == "shared" {
                try? FileManager.default.removeItem(at: SharedFolder.inbox) // left over from an earlier test
            } else {
                inbox = Inbox(folder: .temporaryDirectory.appending(path: UUID().uuidString))
            }
            policyFile = PolicyFile(folder: .temporaryDirectory.appending(path: UUID().uuidString))
            settings = UserDefaults(suiteName: UUID().uuidString) ?? .standard
            reminderCenter = TestReminders()
        }
        if let seconds = arguments.string(forKey: "uitest-pause").flatMap(Double.init) { pauseSeconds = seconds }
        if let seconds = arguments.string(forKey: "uitest-away").flatMap(Double.init) { returnsToTodayAfter = .seconds(seconds) }
        if let start = arguments.string(forKey: "uitest-now").flatMap({ try? Date($0, strategy: .iso8601) }) {
            let launch = Date()
            now = { start.addingTimeInterval(Date().timeIntervalSince(launch)) }
        }
        if let item = arguments.string(forKey: "uitest-item") { firstDraft = CaptureParser.draft(texts: [item], links: []) }
        firstStep = arguments.string(forKey: "uitest-step")
        if let kind = arguments.string(forKey: "uitest-photo") {
            samplePhoto = {
                if kind == "slow" { try await Task.sleep(for: .seconds(8)) }
                return ShareSampleButton.photo.pngData()
            }
        }
        shareSample = arguments.string(forKey: "uitest-share")
        seed = arguments.string(forKey: "uitest-seed")
        switch arguments.string(forKey: "uitest-screen") {
        case "learn": firstTab = .learn
        case "settings": firstTab = .settings
        default: break
        }
        firstPage = arguments.string(forKey: "uitest-article")
        if firstPage != nil { firstTab = .learn }
        showsOpenedLinks = arguments.string(forKey: "uitest-links") == "show"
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

/// Shows the last link that was opened, in place of the browser or the Phone app.
struct OpenedLinks: ViewModifier {
    let isOn: Bool
    @State private var opened: URL?

    func body(content: Content) -> some View {
        if isOn {
            content
                .environment(\.openURL, OpenURLAction { link in
                    opened = link
                    return .handled
                })
                .overlay(alignment: .top) {
                    if let opened { Text(verbatim: "Opened \(opened.absoluteString)").font(.caption) }
                }
        } else {
            content
        }
    }
}

/// Shares the same kinds of things shop apps do.
struct ShareSampleButton: View {
    let kind: String
    private let link = URL(string: "https://shop.example/p/1")! // never exists, so its title can never load

    var body: some View {
        Group {
            switch kind {
            case "link": ShareLink(Text(verbatim: "Share sample"), item: link)
            case "photo": ShareLink(Text(verbatim: "Share sample"), item: photo, preview: SharePreview(Text(verbatim: "Photo"), image: photo))
            case "text": ShareLink(Text(verbatim: "Share sample"), item: "Running shoes ₹2,799")
            default: ShareLink(Text(verbatim: "Share sample"), item: link, message: Text(verbatim: "Running shoes ₹2,799"))
            }
        }
        .buttonStyle(.borderedProminent)
    }

    private var photo: Image { Image(uiImage: Self.photo) }

    nonisolated static var photo: UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 600, height: 400)).image { context in
            UIColor.systemTeal.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 600, height: 400))
            UIColor.white.setFill()
            context.cgContext.fillEllipse(in: CGRect(x: 200, y: 100, width: 200, height: 200))
        }
    }
}

/// Keeps tests away from the phone's real reminders. Says yes when asked.
private actor TestReminders: ReminderCenter {
    private var answer = ReminderPermission.notAsked

    func permission() async -> ReminderPermission { answer }
    func askPermission() async -> Bool {
        answer = .allowed
        return true
    }
    func pendingIDs() async -> Set<String> { [] }
    func add(id: String, title: String, body: String, after: TimeInterval) async throws {}
    func remove(ids: Set<String>) async {}
}
#endif
