import Foundation
import PauseCore
import PauseStore
import Testing

struct PhotoKeeperTests {
    private let folder = temporaryFolder()
    private var photos: PhotoFiles { PhotoFiles(folder: folder.appending(path: "Photos")) }
    private var inbox: Inbox { Inbox(folder: folder.appending(path: "Inbox")) }

    private func item(_ state: DecisionState) -> Decision {
        var item = held("Lamp")
        item.state = state
        item.photoName = PhotoFiles.name(for: item.id)
        return item
    }

    private func exists(_ item: Decision) -> Bool {
        FileManager.default.fileExists(atPath: photos.url(PhotoFiles.name(for: item.id)).path)
    }

    @Test(arguments: [DecisionState.holding, .boughtAnyway, .boughtOnPurpose])
    func writesThePhotoWhenTheItemIsKept(state: DecisionState) async throws {
        let keeper = PhotoKeeper(saver: inbox, photos: photos)
        let item = item(state)
        await keeper.take(Data("small photo".utf8))
        #expect(!exists(item))
        try await keeper.save(item)
        #expect(exists(item))
        #expect(inbox.waiting() == [item])
    }

    @Test(arguments: [DecisionState.skipped, .letGo])
    func deletesThePhotoWhenTheItemIsGone(state: DecisionState) async throws {
        let keeper = PhotoKeeper(saver: inbox, photos: photos)
        var item = item(.holding)
        await keeper.take(Data("small photo".utf8))
        try await keeper.save(item)
        item.state = state
        try await keeper.save(item)
        #expect(!exists(item))
        #expect(inbox.waiting().map(\.photoName) == [nil])
    }

    @Test func photoThatCannotBeWrittenNeverBlocksTheHold() async throws {
        try Data().write(to: folder.appending(path: "Photos")) // a file where the folder should be
        let keeper = PhotoKeeper(saver: inbox, photos: photos)
        await keeper.take(Data("small photo".utf8))
        try await keeper.save(item(.holding))
        #expect(inbox.waiting().map(\.photoName) == [nil])
    }
}
