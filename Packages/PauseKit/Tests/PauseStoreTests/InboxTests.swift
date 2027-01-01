import Foundation
import PauseCore
import PauseStore
import Testing

private struct BrokenStore: DecisionStore {
    struct Broken: Error {}
    func save(_ decision: Decision) async throws { throw Broken() }
    func holding() async throws -> [Decision] { [] }
    func all() async throws -> [Decision] { [] }
}

struct InboxTests {
    private let folder = temporaryFolder()
    private var inbox: Inbox { Inbox(folder: folder) }

    private func files(in folder: URL) -> [String] {
        ((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []).filter { $0.hasSuffix(".json") }
    }

    @Test func importsAndClears() async throws {
        let store = try SwiftDataDecisionStore.open(at: nil)
        try await inbox.save(held("Shoes"))
        try await inbox.save(held("Lamp"))
        #expect(await InboxImporter(inbox: inbox, store: store).run() == 2)
        #expect(try await Set(store.holding().map(\.title)) == ["Shoes", "Lamp"])
        #expect(files(in: folder).isEmpty)
    }

    @Test func makesItsOwnFolder() async throws {
        let inbox = Inbox(folder: folder.appending(path: "not-there-yet"))
        try await inbox.save(held("Shoes"))
        #expect(inbox.waiting().map(\.title) == ["Shoes"])
    }

    @Test func damagedFileDoesNotBlockOthers() async throws {
        let store = try SwiftDataDecisionStore.open(at: nil)
        try Data(#"{"id":"#.utf8).write(to: folder.appending(path: "bad.json"))
        try await inbox.save(held("Shoes"))
        #expect(await InboxImporter(inbox: inbox, store: store).run() == 1)
        #expect(try await store.holding().map(\.title) == ["Shoes"])
        #expect(files(in: folder).isEmpty)
        #expect(files(in: folder.appending(path: "unreadable")) == ["bad.json"])
    }

    @Test func sameProductKeepsFirstWait() async throws {
        let store = try SwiftDataDecisionStore.open(at: nil)
        let first = held("Shoes", link: "https://www.amazon.in/dp/B0X?tag=a", from: 0, to: 24)
        try await store.save(first)
        try await inbox.save(held("Shoes", link: "https://amazon.in/dp/B0X?ref=b", from: 5, to: 29))
        #expect(await InboxImporter(inbox: inbox, store: store).run() == 0)
        #expect(try await store.holding() == [first])
        #expect(files(in: folder).isEmpty)
    }

    @Test func differentItemsFromOneLinkAreBothKept() async throws {
        let store = try SwiftDataDecisionStore.open(at: nil)
        let page = "https://www.instagram.com/someshop"
        try await store.save(held("Red shoes", link: page))
        try await inbox.save(held("Blue lamp", link: page, from: 1))
        #expect(await InboxImporter(inbox: inbox, store: store).run() == 1)
        try await inbox.save(held(" red SHOES", link: page, from: 2))
        try await inbox.save(held("", link: page, from: 3))
        #expect(await InboxImporter(inbox: inbox, store: store).run() == 0)
        #expect(try await Set(store.holding().map(\.title)) == ["Red shoes", "Blue lamp"])
    }

    /// Details that load after the share sheet closed can arrive after the answer.
    @Test func decidedItemNeverGoesBackOnHold() async throws {
        let store = try SwiftDataDecisionStore.open(at: nil)
        var item = held("Shoes")
        item.state = .letGo
        try await store.save(item)
        item.state = .holding
        item.updatedAt = hour(0.1)
        try await store.save(item)
        #expect(try await store.all().map(\.state) == [.letGo])
    }

    @Test func droppedDuplicateLeavesNoPhotoBehind() async throws {
        let store = try SwiftDataDecisionStore.open(at: nil)
        try await store.save(held("Shoes", link: "https://shop.in/p/1"))
        var copy = held("Shoes", link: "https://shop.in/p/1", from: 1)
        copy.photoName = PhotoFiles.name(for: copy.id)
        try await inbox.save(copy)
        let photos = PhotoFiles(folder: folder)
        try Data("photo".utf8).write(to: photos.url(PhotoFiles.name(for: copy.id)))
        _ = await InboxImporter(inbox: inbox, store: store, photos: photos).run()
        #expect(!FileManager.default.fileExists(atPath: photos.url(PhotoFiles.name(for: copy.id)).path))
    }

    @Test func differentProductsStaySeparate() async throws {
        let store = try SwiftDataDecisionStore.open(at: nil)
        try await inbox.save(held("One", link: "https://shop.in/item?id=1"))
        try await inbox.save(held("Two", link: "https://shop.in/item?id=2"))
        #expect(await InboxImporter(inbox: inbox, store: store).run() == 2)
    }

    @Test func decidedProductCanBeHeldAgain() async throws {
        let store = try SwiftDataDecisionStore.open(at: nil)
        var old = held("Shoes", link: "https://shop.in/p/1")
        old.state = .letGo
        try await store.save(old)
        try await inbox.save(held("Shoes", link: "https://shop.in/p/1", from: 48, to: 72))
        #expect(await InboxImporter(inbox: inbox, store: store).run() == 1)
        #expect(try await store.all().count == 2)
    }

    @Test func buyingASharedDuplicateIsStillRecorded() async throws {
        let store = try SwiftDataDecisionStore.open(at: nil)
        try await store.save(held("Shoes", link: "https://shop.in/p/1"))
        var bought = held("Shoes", link: "https://shop.in/p/1", from: 2, to: 26)
        bought.state = .boughtAnyway
        try await inbox.save(bought)
        #expect(await InboxImporter(inbox: inbox, store: store).run() == 1)
        #expect(try await Set(store.all().map(\.state)) == [.holding, .boughtAnyway])
    }

    @Test func failedStoreKeepsFile() async throws {
        try await inbox.save(held("Shoes"))
        #expect(await InboxImporter(inbox: inbox, store: BrokenStore()).run() == 0)
        #expect(files(in: folder).count == 1)
    }

    @Test func laterAnswersUpdateSameItem() async throws {
        let store = try SwiftDataDecisionStore.open(at: nil)
        var item = held("Shoes", link: "https://shop.in/p/1")
        try await inbox.save(item)
        _ = await InboxImporter(inbox: inbox, store: store).run()
        item.alreadyOwn = "Two pairs"
        item.updatedAt = hour(0.1)
        try await inbox.save(item)
        _ = await InboxImporter(inbox: inbox, store: store).run()
        #expect(try await store.all().map(\.alreadyOwn) == ["Two pairs"])
    }

    @Test(arguments: [
        ("https://www.Shop.in/p/1?utm_source=x&size=9&color=red", "shop.in/p/1?color=red&size=9"),
        ("https://shop.in/p/1/", "shop.in/p/1"),
        ("https://shop.in", nil), ("https://shop.in/?gclid=1", nil),
        ("https://www.amazon.in/Sony-WH/dp/B0ABC12345/ref=sr_1_1?qid=17&sr=8-1&th=1", "amazon.in/dp/B0ABC12345"),
        ("https://www.amazon.in/gp/product/B0ABC12345?psc=1", "amazon.in/dp/B0ABC12345"),
        ("https://www.flipkart.com/shoe/p/itm1?pid=SHOE1&lid=L1&otracker=search", "flipkart.com?pid=SHOE1"),
        ("https://www.instagram.com/p/abc/?igsh=xyz", "instagram.com/p/abc"),
        ("https://shop.in/p/1/ref=home", "shop.in/p/1"),
        ("https://shop.in/app#/product/1", "shop.in/app#/product/1"),
    ] as [(String, String?)])
    func linkKeyIgnoresTracking(link: String, key: String?) {
        #expect(held("x", link: link).linkKey == key)
    }
}
