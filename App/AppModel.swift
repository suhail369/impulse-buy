import Foundation
import Observation
import PauseCore
import PauseStore

/// What the Today screen shows, and the only place that changes it.
@MainActor @Observable
final class AppModel {
    private(set) var ready: [Decision] = []
    private(set) var cooling: [Decision] = []
    private(set) var loadFailed = false
    private(set) var offersReminders = false
    private(set) var reminderPermission = ReminderPermission.notAsked
    /// The time the lists were last worked out, used for "9 hours" and similar.
    private(set) var checkedAt: Date

    private let store: any DecisionStore
    private let photos: PhotoFiles
    private let policyFile: PolicyFile
    private let importer: InboxImporter
    private let reminderCenter: any ReminderCenter
    private let reminders: Reminders
    private let reminderQuestion: ReminderQuestion
    private let now: @Sendable () -> Date

    init(
        store: any DecisionStore, inbox: Inbox, photos: PhotoFiles, policyFile: PolicyFile,
        reminderCenter: any ReminderCenter, settings: UserDefaults, now: @escaping @Sendable () -> Date
    ) {
        self.store = store
        self.reminderCenter = reminderCenter
        reminderQuestion = ReminderQuestion(settings: settings)
        self.now = now
        self.photos = photos
        self.policyFile = policyFile
        importer = InboxImporter(inbox: inbox, store: store, photos: photos)
        reminders = Reminders(center: reminderCenter, now: now)
        checkedAt = now()
    }

    /// Brings in shared items, then sorts every hold into ready or cooling off.
    func refresh() async {
        _ = await importer.run()
        reminderPermission = await reminderCenter.permission()
        do {
            let holds = try await store.holding()
            let time = now()
            checkedAt = time
            ready = holds.filter { $0.isReady(at: time) }
            cooling = holds.filter { !$0.isReady(at: time) }
            loadFailed = false
            await reminders.sync(with: holds)
            offersReminders = !holds.isEmpty && reminderQuestion.isOpen(reminderPermission)
        } catch {
            loadFailed = true
        }
    }

    /// Returns true once the answer is saved.
    func decide(_ decision: Decision, as state: DecisionState, wantAfter: Int?) async -> Bool {
        var decided = decision
        decided.state = state
        decided.wantAfter = wantAfter
        decided.decidedAt = now()
        decided.updatedAt = now()
        do {
            try await saver(keeping: PhotoKeeper(saver: store, photos: photos)).save(decided)
            await refresh()
            return true
        } catch {
            return false
        }
    }

    func newCapture(_ draft: CaptureDraft = CaptureDraft()) -> Capture {
        let keeper = PhotoKeeper(saver: store, photos: photos)
        let flow = CaptureFlow(draft: draft, policy: policyFile.load(), saver: saver(keeping: keeper), now: now)
        return Capture(flow: flow, photos: keeper)
    }

    func photoFile(of decision: Decision) -> URL? {
        decision.photoName.map(photos.url)
    }

    private func saver(keeping photos: PhotoKeeper) -> any DecisionSaving {
        RemindingSaver(saver: photos, reminders: reminders)
    }

    /// Only this brings up Apple's permission question.
    func acceptReminders() async {
        reminderQuestion.markAnswered()
        offersReminders = false
        _ = await reminderCenter.askPermission()
        await refresh()
    }

    /// Settings can still turn them on later.
    func declineReminders() {
        reminderQuestion.markAnswered()
        offersReminders = false
    }

    /// Rounded up, so it never promises something sooner than it comes.
    static func timeLeft(until end: Date, now: Date) -> String {
        let hours = end.timeIntervalSince(now) / 3_600
        if hours < 1 { return String(localized: "Under an hour") }
        if hours <= 48 {
            let count = Int(hours.rounded(.up))
            return count == 1 ? String(localized: "1 hour") : String(localized: "\(count) hours")
        }
        return String(localized: "\(Int((hours / 24).rounded(.up))) days")
    }
}
