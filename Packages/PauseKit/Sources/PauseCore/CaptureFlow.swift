import Foundation
import Observation

/// Takes one item from the first breath to a hold or a decision.
/// The app and the share button both use it, with different savers.
@MainActor @Observable
public final class CaptureFlow {
    public enum Step: Equatable, Sendable {
        case pause, reflect, decideNow, finished
    }

    public enum PlannedWait: Equatable, Sendable {
        case none, hours(Int), untilMorning
    }

    public private(set) var step = Step.pause
    public private(set) var saveFailed = false
    public var decision: Decision

    private let policy: HoldPolicy
    private let saver: any DecisionSaving
    private let now: @Sendable () -> Date
    private let calendar: Calendar
    private var isSaving = false

    public init(
        draft: CaptureDraft, policy: HoldPolicy, saver: any DecisionSaving,
        now: @escaping @Sendable () -> Date = { Date() }, calendar: Calendar = .autoupdatingCurrent
    ) {
        self.policy = policy
        self.saver = saver
        self.now = now
        self.calendar = calendar
        let start = now()
        decision = Decision(
            title: draft.title ?? "", price: draft.price, link: draft.link, photoName: draft.photoName,
            createdAt: start, holdEndsAt: start, updatedAt: start
        )
    }

    /// Adds details that arrive late, such as a shared link's title. Never replaces what is already there.
    public func fill(from draft: CaptureDraft) {
        if decision.title.isEmpty { decision.title = draft.title ?? "" }
        if decision.price == nil { decision.price = draft.price }
        if decision.link == nil { decision.link = draft.link }
        if decision.photoName == nil { decision.photoName = draft.photoName }
    }

    /// When the hold would end with the price known so far. Counted from the start of the pause.
    public var plannedEnd: Date {
        policy.holdEnd(for: decision.price, from: decision.createdAt, calendar: calendar)
    }

    /// What to promise on the button, such as "Hold for 72 hours".
    public var plannedWait: PlannedWait {
        let hours = policy.tier(for: decision.price).hours
        if plannedEnd != decision.createdAt.addingTimeInterval(TimeInterval(hours) * 3_600) { return .untilMorning }
        return hours == 0 ? .none : .hours(hours)
    }

    public func skip() async { await save(as: .skipped, then: .finished) }

    public func buyAnyway() async { await save(as: .boughtAnyway, then: .finished) }

    /// Saves at once, so leaving during the questions still keeps the item on hold.
    public func hold() async { await save(as: .holding, then: .reflect) }

    /// Once the item is on hold, a new photo is saved straight away too.
    public func addPhoto(named name: String) async {
        decision.photoName = name
        if step == .reflect { await hold() }
    }

    public func finishReflecting() async {
        await save(as: .holding, then: plannedEnd <= now() ? .decideNow : .finished)
    }

    public func decide(_ state: DecisionState) async { await save(as: state, then: .finished) }

    private func save(as state: DecisionState, then next: Step) async {
        guard !isSaving else { return }
        isSaving = true
        defer { isSaving = false }

        let time = now()
        let end = plannedEnd
        let decidedAt = state == .holding ? nil : time
        var saved = decision
        saved.state = state
        saved.holdEndsAt = end
        saved.decidedAt = decidedAt
        saved.updatedAt = time
        do {
            try await saver.save(saved)
        } catch {
            saveFailed = true
            return
        }
        // Copy field by field: a shared link's title may have arrived while saving.
        decision.state = state
        decision.holdEndsAt = end
        decision.decidedAt = decidedAt
        decision.updatedAt = time
        saveFailed = false
        step = next
    }
}
