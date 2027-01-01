import Foundation
import PauseCore
import PauseStore
import Testing
@testable import Cartnap

actor FakeCenter: ReminderCenter {
    private(set) var pending: Set<String> = []
    private(set) var timesAsked = 0
    private var answer: ReminderPermission

    init(_ answer: ReminderPermission) { self.answer = answer }

    func permission() -> ReminderPermission { answer }
    func askPermission() -> Bool {
        timesAsked += 1
        answer = .allowed
        return true
    }
    func pendingIDs() -> Set<String> { pending }
    func add(id: String, title: String, body: String, after: TimeInterval) { pending.insert(id) }
    func remove(ids: Set<String>) { pending.subtract(ids) }
}

final class TestClock: @unchecked Sendable {
    var now = Date(timeIntervalSinceReferenceDate: 820_000_000)
    func hours(_ hours: Double) -> Date { now.addingTimeInterval(hours * 3_600) }
}

@MainActor struct AppModelTests {
    private let clock = TestClock()
    private let store: any DecisionStore
    private let inbox: Inbox
    private let center: FakeCenter
    private let policyFile = PolicyFile(folder: .temporaryDirectory.appending(path: "cartnap-policy-\(UUID())"))
    private let photos = PhotoFiles(folder: .temporaryDirectory.appending(path: "cartnap-photos-\(UUID())"))
    private let model: AppModel

    init() throws {
        try self.init(.allowed)
    }

    private init(_ permission: ReminderPermission) throws {
        store = try SwiftDataDecisionStore.open(at: nil)
        inbox = Inbox(folder: .temporaryDirectory.appending(path: "cartnap-\(UUID())"))
        center = FakeCenter(permission)
        model = AppModel(
            store: store, inbox: inbox, photos: photos, policyFile: policyFile, reminderCenter: center,
            settings: UserDefaults(suiteName: "cartnap-\(UUID())")!, now: { [clock] in clock.now }
        )
    }

    private func held(_ title: String, endsIn hours: Double) -> Decision {
        Decision(title: title, createdAt: clock.hours(hours - 24), holdEndsAt: clock.hours(hours), updatedAt: clock.now)
    }

    @Test func refreshImportsThenSplits() async throws {
        try await inbox.save(held("Jacket", endsIn: 9))
        try await store.save(held("Shoes", endsIn: -1))
        await model.refresh()
        #expect(model.cooling.map(\.title) == ["Jacket"])
        #expect(model.ready.map(\.title) == ["Shoes"])
    }

    @Test func itemBecomesReadyWhileOpen() async throws {
        try await store.save(held("Jacket", endsIn: 9))
        await model.refresh()
        #expect(model.ready.isEmpty)
        clock.now = clock.hours(9)
        await model.refresh()
        #expect(model.ready.map(\.title) == ["Jacket"])
        #expect(model.cooling.isEmpty)
    }

    @Test func decidingClearsReminder() async throws {
        let item = held("Jacket", endsIn: 9)
        try await store.save(item)
        await model.refresh()
        #expect(await center.pending == [item.id.uuidString])
        clock.now = clock.hours(0.1)
        #expect(await model.decide(item, as: .letGo, wantAfter: 2))
        #expect(model.ready.isEmpty && model.cooling.isEmpty)
        #expect(await center.pending.isEmpty)
        let saved = try await store.all().first
        #expect(saved?.state == .letGo)
        #expect(saved?.wantAfter == 2)
        #expect(saved?.decidedAt == clock.now)
    }

    @Test func letGoDeletesPhoto() async throws {
        var item = held("Jacket", endsIn: -1)
        let pixel = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==")!
        item.photoName = try photos.save(pixel, id: item.id)
        try await store.save(item)
        #expect(await model.decide(item, as: .letGo, wantAfter: nil))
        #expect(!FileManager.default.fileExists(atPath: photos.url(PhotoFiles.name(for: item.id)).path))
    }

    @Test func holdingSetsReminderStraightAway() async throws {
        let flow = model.newCapture().flow
        await flow.hold()
        #expect(await center.pending == [flow.decision.id.uuidString])
    }

    @Test(arguments: [(4_270, "3 days"), (2_910, "3 days"), (2_880, "48 hours"), (490, "9 hours"), (60, "1 hour"), (20, "Under an hour")])
    func timeLeftRoundsUp(minutes: Double, text: String) {
        #expect(AppModel.timeLeft(until: clock.hours(minutes / 60), now: clock.now) == text)
    }

    @Test func asksAboutRemindersOnceAfterFirstHold() async throws {
        let model = try AppModelTests(.notAsked)
        await model.model.refresh()
        #expect(!model.model.offersReminders)
        try await model.store.save(model.held("Jacket", endsIn: 9))
        await model.model.refresh()
        #expect(model.model.offersReminders)
        #expect(await model.center.timesAsked == 0)

        model.model.declineReminders()
        await model.model.refresh()
        #expect(!model.model.offersReminders)
        #expect(await model.center.timesAsked == 0)
    }

    @Test func notNowCanBeChangedLater() async throws {
        let model = try AppModelTests(.notAsked)
        let item = model.held("Jacket", endsIn: 9)
        try await model.store.save(item)
        await model.model.refresh()
        model.model.declineReminders()
        #expect(model.model.reminderPermission == .notAsked)
        await model.model.acceptReminders()
        #expect(model.model.reminderPermission == .allowed)
        #expect(await model.center.pending == [item.id.uuidString])
    }

    /// iOS shows its question only once, so "Yes, remind me" would do nothing.
    @Test func refusedRemindersAreNotOffered() async throws {
        let model = try AppModelTests(.denied)
        try await model.store.save(model.held("Jacket", endsIn: 9))
        await model.model.refresh()
        #expect(!model.model.offersReminders)
        #expect(model.model.reminderPermission == .denied)
    }

    @Test func acceptingRemindersSetsThemForEarlierHolds() async throws {
        let model = try AppModelTests(.notAsked)
        let item = model.held("Jacket", endsIn: 9)
        try await model.store.save(item)
        await model.model.refresh()
        await model.model.acceptReminders()
        #expect(await model.center.timesAsked == 1)
        #expect(await model.center.pending == [item.id.uuidString])
        #expect(!model.model.offersReminders)
    }

    @Test func unreadableStoreSaysSo() async {
        let model = AppModel(
            store: UnavailableStore(), inbox: inbox, photos: photos, policyFile: policyFile, reminderCenter: center,
            settings: UserDefaults(suiteName: "cartnap-\(UUID())")!, now: { [clock] in clock.now }
        )
        await model.refresh()
        #expect(model.loadFailed)
        #expect(await !model.decide(held("Jacket", endsIn: -1), as: .letGo, wantAfter: nil))
    }
}
