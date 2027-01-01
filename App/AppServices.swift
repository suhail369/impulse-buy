import Foundation
import PauseCore
import PauseStore

/// What the app is built from. UI tests swap parts of it through launch arguments.
struct AppServices {
    var store: any DecisionStore
    var now: @Sendable () -> Date = { Date() }
    var pauseSeconds = 8.0
    var startsInCapture = false
    var firstDraft = CaptureDraft()
    #if DEBUG
    /// Opens a later step for screenshots: "hold", "reflected" or "skip".
    var firstStep: String?
    #endif

    static func live() -> AppServices {
        var services = AppServices(store: openStore(at: URL.applicationSupportDirectory.appending(path: "Cartnap.store")))
        #if DEBUG
        services.applyTestArguments(.standard)
        #endif
        return services
    }

    private static func openStore(at file: URL?) -> any DecisionStore {
        if let file {
            try? FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        }
        return (try? SwiftDataDecisionStore.open(at: file)) ?? UnavailableStore()
    }

    #if DEBUG
    /// Launch arguments such as `-uitest-pause 0` arrive as settings.
    private mutating func applyTestArguments(_ arguments: UserDefaults) {
        switch arguments.string(forKey: "uitest-store") {
        case "memory": store = Self.openStore(at: nil)
        case "broken": store = UnavailableStore()
        default: break
        }
        if let seconds = arguments.string(forKey: "uitest-pause").flatMap(Double.init) { pauseSeconds = seconds }
        if let start = arguments.string(forKey: "uitest-now").flatMap({ try? Date($0, strategy: .iso8601) }) {
            let launch = Date()
            now = { start.addingTimeInterval(Date().timeIntervalSince(launch)) }
        }
        if let item = arguments.string(forKey: "uitest-item") { firstDraft = CaptureParser.draft(texts: [item], links: []) }
        if let step = arguments.string(forKey: "uitest-step") { firstStep = step }
        startsInCapture = arguments.string(forKey: "uitest-screen") == "capture"
    }
    #endif
}

/// Used when the saved decisions cannot be opened, so the app says so instead of crashing.
struct UnavailableStore: DecisionStore {
    struct Unavailable: Error {}
    func save(_ decision: Decision) async throws { throw Unavailable() }
    func holding() async throws -> [Decision] { throw Unavailable() }
    func all() async throws -> [Decision] { throw Unavailable() }
}
