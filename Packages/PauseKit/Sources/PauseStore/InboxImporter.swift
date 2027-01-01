import Foundation
import PauseCore

/// Moves items from the share button's folder into the app's own store.
public struct InboxImporter: Sendable {
    private let inbox: Inbox
    private let store: any DecisionStore
    private let photos: PhotoFiles?

    public init(inbox: Inbox, store: any DecisionStore, photos: PhotoFiles? = nil) {
        self.inbox = inbox
        self.store = store
        self.photos = photos
    }

    /// Returns how many items were saved. An item that could not be saved stays for next time.
    public func run() async -> Int {
        var saved = 0
        for item in inbox.waiting() {
            do {
                if try await isAlreadyHeld(item) {
                    if let name = item.photoName { photos?.delete(name) }
                } else {
                    try await store.save(item)
                    saved += 1
                }
                inbox.remove(item.id)
            } catch {
                continue
            }
        }
        return saved
    }

    /// Sharing the same product twice keeps the first wait.
    private func isAlreadyHeld(_ item: Decision) async throws -> Bool {
        guard item.state == .holding, let key = item.linkKey else { return false }
        return try await store.holding().contains { $0.id != item.id && $0.linkKey == key }
    }
}
