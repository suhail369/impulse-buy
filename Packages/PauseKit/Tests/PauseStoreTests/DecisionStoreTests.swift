import Foundation
import PauseCore
import PauseStore
import Testing

struct DecisionStoreTests {
    @Test func savesAndReadsBack() async throws {
        let store = try SwiftDataDecisionStore.open(at: nil)
        let full = Decision(
            title: "Headphones", price: .rupees(4_999), link: URL(string: "https://shop.in/p/1"), photoName: "a.jpg",
            createdAt: hour(0), holdEndsAt: hour(72), state: .boughtOnPurpose, alreadyOwn: "Wired earphones",
            wantBefore: 6, wantAfter: 2, triggers: [.bored, .bigSale], decidedAt: hour(73), updatedAt: hour(73)
        )
        try await store.save(full)
        #expect(try await store.all() == [full])
    }

    @Test func sameIDReplaces() async throws {
        let store = try SwiftDataDecisionStore.open(at: nil)
        var item = held("Shoe")
        try await store.save(item)
        item.title = "Shoes"
        try await store.save(item)
        #expect(try await store.all().map(\.title) == ["Shoes"])
    }

    @Test func olderCopyNeverWins() async throws {
        let store = try SwiftDataDecisionStore.open(at: nil)
        let old = held("Shoes")
        var decided = old
        decided.state = .letGo
        decided.updatedAt = hour(1)
        try await store.save(decided)
        try await store.save(old)
        #expect(try await store.all().map(\.state) == [.letGo])
    }

    @Test func holdingIsSoonestFirst() async throws {
        let store = try SwiftDataDecisionStore.open(at: nil)
        var gone = held("Gone", to: 1)
        gone.state = .letGo
        for item in [held("Later", to: 72), gone, held("Sooner", to: 24)] { try await store.save(item) }
        #expect(try await store.holding().map(\.title) == ["Sooner", "Later"])
    }

    @Test func survivesReopening() async throws {
        let file = temporaryFolder().appending(path: "Cartnap.store")
        let item = held("Shoes")
        try await SwiftDataDecisionStore.open(at: file).save(item)
        #expect(try await SwiftDataDecisionStore.open(at: file).all() == [item])
    }
}
