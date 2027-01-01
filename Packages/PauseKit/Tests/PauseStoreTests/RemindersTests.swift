import Foundation
import PauseCore
import PauseStore
import Testing

actor FakeCenter: ReminderCenter {
    struct Request: Equatable { var title: String; var body: String; var after: TimeInterval }
    private(set) var requests: [String: Request] = [:]
    private var allowed: Bool

    init(allowed: Bool = true, pending: [String] = []) {
        self.allowed = allowed
        for id in pending { requests[id] = Request(title: "", body: "", after: 1) }
    }

    func setAllowed(_ value: Bool) { allowed = value }
    func permission() -> ReminderPermission { allowed ? .allowed : .notAsked }
    func askPermission() -> Bool { allowed }
    func pendingIDs() -> Set<String> { Set(requests.keys) }
    func add(id: String, title: String, body: String, after: TimeInterval) {
        requests[id] = Request(title: title, body: body, after: after)
    }
    func remove(ids: Set<String>) { ids.forEach { requests[$0] = nil } }
}

struct RemindersTests {
    private func reminders(_ center: FakeCenter) -> Reminders {
        Reminders(center: center, now: { hour(0) })
    }

    @Test func textNamesNothing() async {
        let center = FakeCenter()
        let item = held("Headphones", to: 24)
        #expect(await reminders(center).schedule(item))
        #expect(await center.requests == [item.id.uuidString: .init(
            title: "Something is ready to decide", body: "Take a look when it suits you.", after: 24 * 3_600
        )])
    }

    @Test func questionClosesOnceAnswered() {
        let question = ReminderQuestion(settings: UserDefaults(suiteName: UUID().uuidString)!)
        #expect(question.isOpen(.notAsked))
        #expect(!question.isOpen(.allowed))
        #expect(!question.isOpen(.denied))
        question.markAnswered()
        #expect(!question.isOpen(.notAsked))
    }

    @Test func syncAddsMissingAndRemovesOld() async {
        let (a, b, c) = (held("A"), held("B"), held("C"))
        let center = FakeCenter(pending: [a.id.uuidString, b.id.uuidString])
        await reminders(center).sync(with: [b, c])
        #expect(await center.pendingIDs() == [b.id.uuidString, c.id.uuidString])
    }

    @Test func syncMovesAReminderWhenTheWaitChanged() async {
        let center = FakeCenter()
        var item = held("A", to: 24)
        await reminders(center).sync(with: [item])
        item.holdEndsAt = hour(72)
        await reminders(center).sync(with: [item])
        #expect(await center.requests[item.id.uuidString]?.after == 72 * 3_600)
    }

    @Test func notAllowedIsSilent() async {
        let center = FakeCenter(allowed: false)
        #expect(await reminders(center).schedule(held("A")) == false)
        #expect(await center.requests.isEmpty)
    }

    @Test func laterPermissionCatchesUp() async {
        let center = FakeCenter(allowed: false)
        let items = [held("A", to: 24), held("B", to: 72)]
        for item in items { _ = await reminders(center).schedule(item) }
        await center.setAllowed(true)
        await reminders(center).sync(with: items)
        #expect(await center.pendingIDs() == Set(items.map(\.id.uuidString)))
    }

    @Test func pastHoldsGetNone() async {
        let center = FakeCenter()
        let past = held("A", from: -25, to: -1)
        #expect(await reminders(center).schedule(past) == false)
        await reminders(center).sync(with: [past])
        #expect(await center.requests.isEmpty)
    }

    @Test func staysUnderAppleLimit() async {
        let center = FakeCenter()
        let items = (1...70).map { held("\($0)", to: Double($0)) }
        await reminders(center).sync(with: items.reversed())
        #expect(await center.pendingIDs() == Set(items.prefix(60).map(\.id.uuidString)))
    }

    @Test func scheduleClearsDecidedItem() async {
        var item = held("A")
        let center = FakeCenter(pending: [item.id.uuidString])
        item.state = .letGo
        #expect(await reminders(center).schedule(item) == false)
        #expect(await center.requests.isEmpty)
    }
}
