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
    private var isAnswering = false
    private var lastSaved: Decision?
    private var lastWrite: Task<Bool, Never>?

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
    /// They are saved even when the questions are already over.
    public func fill(from draft: CaptureDraft) async {
        if decision.title.isEmpty { decision.title = draft.title ?? "" }
        if decision.price == nil { decision.price = draft.price }
        if decision.link == nil { decision.link = draft.link }
        if decision.photoName == nil { decision.photoName = draft.photoName }
        await saveProgress()
    }

    /// Keeps what was answered so far, for someone who leaves halfway. Does nothing before the first choice.
    public func saveProgress() async {
        if decision != lastSaved { _ = await write(as: nil) }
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

    /// The way out always works, even when nothing can be saved.
    public func skip() async { await answer(.skipped, then: .finished, evenIfNotSaved: true) }

    public func buyAnyway() async { await answer(.boughtAnyway, then: .finished) }

    /// Saves at once, so leaving during the questions still keeps the item on hold.
    public func hold() async { await answer(.holding, then: .reflect) }

    /// A second photo has the same name as the first, so this saves even when nothing else changed.
    public func addPhoto(named name: String) async {
        decision.photoName = name
        _ = await write(as: nil)
    }

    public func finishReflecting() async {
        await answer(.holding, then: plannedEnd <= now() ? .decideNow : .finished)
    }

    public func decide(_ state: DecisionState) async { await answer(state, then: .finished) }

    /// Ignores a second tap while the first is being saved.
    private func answer(_ state: DecisionState, then next: Step, evenIfNotSaved: Bool = false) async {
        guard !isAnswering else { return }
        isAnswering = true
        defer { isAnswering = false }
        let isSaved = await write(as: state)
        guard isSaved || evenIfNotSaved else { return }
        decision.state = state
        step = next
    }

    /// Writes run one after another, so a late detail never overtakes an answer. Nil keeps the answer there is.
    private func write(as answer: DecisionState?) async -> Bool {
        let earlier = lastWrite
        let write = Task {
            _ = await earlier?.value
            return await writeNow(as: answer)
        }
        lastWrite = write
        return await write.value
    }

    private func writeNow(as answer: DecisionState?) async -> Bool {
        // Without an answer there is nothing to add to until the person has chosen something.
        if answer == nil, lastSaved == nil { return false }
        let state = answer ?? decision.state
        let time = now()
        var saved = decision
        saved.state = state
        saved.holdEndsAt = plannedEnd
        saved.decidedAt = state == .holding ? nil : decision.decidedAt ?? time
        saved.updatedAt = time
        do {
            try await saver.save(saved)
        } catch {
            saveFailed = true
            return false
        }
        // Copy field by field: a shared link's title may have arrived while saving.
        decision.state = saved.state
        decision.holdEndsAt = saved.holdEndsAt
        decision.decidedAt = saved.decidedAt
        decision.updatedAt = saved.updatedAt
        lastSaved = saved
        saveFailed = false
        return true
    }
}
