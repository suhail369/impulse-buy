import Foundation
import PauseCore
import PauseStore

/// What the app is built from. UI tests swap parts of it through launch arguments.
struct AppServices {
    var store: any DecisionStore
    var inbox: Inbox
    var photos = PhotoFiles(folder: SharedFolder.photos)
    var policyFile = PolicyFile(folder: SharedFolder.url)
    var reminderCenter: any ReminderCenter = SystemReminderCenter()
    var settings = SharedFolder.settings
    var now: @Sendable () -> Date = { Date() }
    var pauseSeconds = 8.0
    var startsInCapture = false
    var firstTab = AppTab.today
    /// Away for this long, Cartnap opens on Today again, so nobody who picks up the phone lands on what was read last.
    var returnsToTodayAfter = Duration.seconds(300)
    var firstDraft = CaptureDraft()
    /// An article or a hub for the Learn tab to open. Only tests set it.
    var firstPage: String?
    /// Used by tests in place of Apple's photo picker.
    var samplePhoto: (@Sendable () async throws -> Data?)?
    #if DEBUG
    /// Opens a later step for screenshots: "hold", "reflected" or "skip".
    var firstStep: String?
    /// Items to start with: "ready" for one, "full" for four.
    var seed: String?
    /// What a "Share sample" button shares, so the share button can be tested without a shop app.
    var shareSample: String?
    /// Shows which link was opened instead of leaving the app.
    var showsOpenedLinks = false
    #endif

    static func live() -> AppServices {
        var services = AppServices(
            store: openStore(at: URL.applicationSupportDirectory.appending(path: "Cartnap.store")),
            inbox: Inbox(folder: SharedFolder.inbox)
        )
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
}

/// Used when the saved decisions cannot be opened, so the app says so instead of crashing.
struct UnavailableStore: DecisionStore {
    struct Unavailable: Error {}
    func save(_ decision: Decision) async throws { throw Unavailable() }
    func holding() async throws -> [Decision] { throw Unavailable() }
    func all() async throws -> [Decision] { throw Unavailable() }
}
