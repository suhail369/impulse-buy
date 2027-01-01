import Foundation
import PauseCore
import Testing

private actor SpySaver: DecisionSaving {
    struct Broken: Error {}
    private(set) var saved: [Decision] = []
    private var isBroken = false
    private var delay = Duration.zero

    func setBroken(_ value: Bool) { isBroken = value }
    func setDelay(_ value: Duration) { delay = value }

    func save(_ decision: Decision) async throws {
        try await Task.sleep(for: delay)
        if isBroken { throw Broken() }
        saved.append(decision)
    }
}

private final class Clock: @unchecked Sendable {
    var now: Date
    init(_ text: String) { now = at(text) }
}

@MainActor struct CaptureFlowTests {
    private let saver = SpySaver()

    private func flow(_ clock: Clock, title: String? = "Shoes", rupees: Int? = nil, link: URL? = nil) -> CaptureFlow {
        CaptureFlow(
            draft: CaptureDraft(title: title, price: rupees.map(Money.rupees), link: link),
            policy: .standard, saver: saver, now: { clock.now }, calendar: india
        )
    }

    @Test func skipSavesAndFinishes() async {
        let flow = flow(Clock("2027-01-04 14:00"))
        await flow.skip()
        #expect(await saver.saved.map(\.state) == [.skipped])
        #expect(flow.step == .finished)
    }

    @Test func holdSavesBeforeQuestions() async {
        let flow = flow(Clock("2027-01-04 14:00"))
        await flow.hold()
        #expect(await saver.saved.map(\.state) == [.holding])
        #expect(flow.step == .reflect)
    }

    @Test func leavingAfterHoldKeepsWait() async {
        let flow = flow(Clock("2027-01-04 14:00"), rupees: 4_999)
        await flow.hold()
        #expect(await saver.saved.last?.holdEndsAt == at("2027-01-07 14:00"))
    }

    @Test func priceAddedLaterCountsFromStart() async {
        let clock = Clock("2027-01-04 14:00")
        let flow = flow(clock)
        await flow.hold()
        clock.now = at("2027-01-04 14:05")
        flow.decision.price = .rupees(4_999)
        #expect(flow.plannedEnd == at("2027-01-07 14:00"))
        await flow.finishReflecting()
        let saved = await saver.saved.last
        #expect(saved?.holdEndsAt == at("2027-01-07 14:00"))
        #expect(saved?.updatedAt == clock.now)
        #expect(flow.step == .finished)
    }

    @Test func smallByDayDecidesNow() async {
        let clock = Clock("2027-01-04 14:00")
        let flow = flow(clock, rupees: 299)
        await flow.hold()
        await flow.finishReflecting()
        #expect(flow.step == .decideNow)
        clock.now = at("2027-01-04 14:02")
        await flow.decide(.letGo)
        let saved = await saver.saved.last
        #expect(saved?.state == .letGo)
        #expect(saved?.decidedAt == clock.now)
        #expect(flow.step == .finished)
    }

    @Test func smallAtNightWaits() async {
        let flow = flow(Clock("2027-01-04 23:30"), rupees: 299)
        await flow.hold()
        await flow.finishReflecting()
        #expect(flow.step == .finished)
        #expect(await saver.saved.last?.holdEndsAt == at("2027-01-05 09:00"))
    }

    @Test func buyAnywayIsRecorded() async {
        let flow = flow(Clock("2027-01-04 14:00"))
        await flow.buyAnyway()
        #expect(await saver.saved.map(\.state) == [.boughtAnyway])
        #expect(flow.step == .finished)
    }

    @Test func failedSaveStaysPut() async {
        let flow = flow(Clock("2027-01-04 14:00"))
        await saver.setBroken(true)
        await flow.hold()
        #expect(flow.saveFailed)
        #expect(flow.step == .pause)

        let id = flow.decision.id
        await saver.setBroken(false)
        await flow.hold()
        #expect(!flow.saveFailed)
        #expect(await saver.saved.map(\.id) == [id])
        #expect(flow.step == .reflect)
    }

    @Test(arguments: [
        (nil, "https://www.amazon.in/dp/B0X", "amazon.in"),
        ("  ", nil, "Something I spotted"),
        ("Shoes", "https://shop.in/p/1", "Shoes"),
    ] as [(String?, String?, String)])
    func neverBlankTitle(title: String?, link: String?, shown: String) {
        let flow = flow(Clock("2027-01-04 14:00"), title: title, link: link.flatMap(URL.init(string:)))
        #expect(flow.decision.displayTitle == shown)
    }

    @Test(arguments: [
        ("2027-01-04 14:00", 299, .none), ("2027-01-04 14:00", nil, .hours(24)), ("2027-01-04 14:00", 4_999, .hours(72)),
        ("2027-01-04 14:00", 20_000, .hours(168)), ("2027-01-04 23:30", 299, .untilMorning), ("2027-01-04 23:30", 1_899, .untilMorning),
    ] as [(String, Int?, CaptureFlow.PlannedWait)])
    func describesTheWait(start: String, rupees: Int?, wait: CaptureFlow.PlannedWait) {
        #expect(flow(Clock(start), rupees: rupees).plannedWait == wait)
    }

    @Test func photoAddedDuringQuestionsIsSavedAtOnce() async {
        let flow = flow(Clock("2027-01-04 14:00"))
        await flow.hold()
        await flow.addPhoto(named: "a.jpg")
        #expect(await saver.saved.map(\.photoName) == [nil, "a.jpg"])
        #expect(await saver.saved.last?.state == .holding)
        #expect(flow.step == .reflect)
    }

    @Test func photoAddedBeforeHoldingWaitsForTheHold() async {
        let flow = flow(Clock("2027-01-04 14:00"))
        await flow.addPhoto(named: "a.jpg")
        #expect(await saver.saved.isEmpty)
        await flow.hold()
        #expect(await saver.saved.map(\.photoName) == ["a.jpg"])
    }

    @Test func answersAreSavedBeforeTheQuestionsAreFinished() async {
        let flow = flow(Clock("2027-01-04 14:00"), title: nil)
        await flow.hold()
        flow.decision.title = "Denim jacket"
        flow.decision.price = .rupees(20_000)
        await flow.saveProgress()
        let saved = await saver.saved.last
        #expect(saved?.title == "Denim jacket")
        #expect(saved?.holdEndsAt == at("2027-01-11 14:00"))
        #expect(saved?.state == .holding)
        #expect(flow.step == .reflect)
    }

    @Test func progressIsSavedOnlyWhenSomethingChanged() async {
        let flow = flow(Clock("2027-01-04 14:00"))
        flow.decision.title = "Boots"
        await flow.saveProgress()
        #expect(await saver.saved.isEmpty, "Nothing is kept before the person chooses")
        await flow.hold()
        await flow.saveProgress()
        #expect(await saver.saved.count == 1)
    }

    @Test func buttonStillWorksWhileProgressIsSaving() async throws {
        let flow = flow(Clock("2027-01-04 14:00"))
        await flow.hold()
        await saver.setDelay(.milliseconds(200))
        flow.decision.alreadyOwn = "Two pairs"
        let progress = Task { await flow.saveProgress() }
        try await Task.sleep(for: .milliseconds(50))
        flow.decision.wantBefore = 6
        await flow.finishReflecting()
        await progress.value
        #expect(flow.step == .finished)
        #expect(await saver.saved.last?.wantBefore == 6)
    }

    @Test func detailsThatArriveAfterTheEndAreSaved() async {
        let flow = flow(Clock("2027-01-04 14:00"), title: nil)
        await flow.hold()
        await flow.finishReflecting()
        await flow.fill(from: CaptureDraft(title: "Shoes"))
        await flow.addPhoto(named: "a.jpg")
        let saved = await saver.saved.last
        #expect(saved?.title == "Shoes")
        #expect(saved?.photoName == "a.jpg")
        #expect(flow.step == .finished)
    }

    @Test func changedPhotoIsSavedUnderTheSameName() async {
        let flow = flow(Clock("2027-01-04 14:00"))
        await flow.hold()
        await flow.addPhoto(named: "a.jpg")
        await flow.addPhoto(named: "a.jpg")
        #expect(await saver.saved.count == 3)
    }

    @Test func lateDetailsNeverUndoAnAnswer() async {
        let flow = flow(Clock("2027-01-04 14:00"), title: nil, rupees: 299)
        await flow.hold()
        await flow.finishReflecting()
        await flow.decide(.letGo)
        await flow.fill(from: CaptureDraft(title: "Phone case"))
        #expect(await saver.saved.last?.state == .letGo)
        #expect(await saver.saved.last?.title == "Phone case")
    }

    @Test func skipWorksEvenWhenNothingCanBeSaved() async {
        let flow = flow(Clock("2027-01-04 14:00"))
        await saver.setBroken(true)
        await flow.hold()
        #expect(flow.step == .pause)
        await flow.skip()
        #expect(flow.step == .finished)
        #expect(flow.decision.state == .skipped)
    }

    @Test func lateDetailsFillOnlyTheGaps() async {
        let flow = flow(Clock("2027-01-04 14:00"), title: "My own name")
        let link = URL(string: "https://shop.in/p/1")!
        await flow.fill(from: CaptureDraft(title: "Shop's name", price: .rupees(499), link: link))
        #expect(flow.decision.title == "My own name")
        #expect(flow.decision.price == .rupees(499))
        #expect(flow.decision.link == link)
        await flow.fill(from: CaptureDraft(price: .rupees(1)))
        #expect(flow.decision.price == .rupees(499))
    }

    @Test func readyOnlyWhenHeldAndOver() async {
        let flow = flow(Clock("2027-01-04 14:00"), rupees: 1_899)
        await flow.hold()
        var held = flow.decision
        #expect(!held.isReady(at: at("2027-01-05 13:59")))
        #expect(held.isReady(at: at("2027-01-05 14:00")))
        held.state = .letGo
        #expect(!held.isReady(at: at("2027-01-05 14:00")))
    }
}
