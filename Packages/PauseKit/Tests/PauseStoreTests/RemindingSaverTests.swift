import Foundation
import PauseCore
import PauseStore
import Testing

struct RemindingSaverTests {
    private struct Broken: DecisionSaving {
        struct Failure: Error {}
        func save(_ decision: Decision) async throws { throw Failure() }
    }

    @Test func remindsAsSoonAsTheHoldIsSaved() async throws {
        let inbox = Inbox(folder: temporaryFolder())
        let center = FakeCenter()
        let item = held("Shoes")
        try await RemindingSaver(saver: inbox, reminders: Reminders(center: center, now: { hour(0) })).save(item)
        #expect(inbox.waiting() == [item])
        #expect(await center.pendingIDs() == [item.id.uuidString])
    }

    @Test func failedSaveSetsNoReminder() async {
        let center = FakeCenter()
        let saver = RemindingSaver(saver: Broken(), reminders: Reminders(center: center, now: { hour(0) }))
        await #expect(throws: Broken.Failure.self) { try await saver.save(held("Shoes")) }
        #expect(await center.requests.isEmpty)
    }
}
