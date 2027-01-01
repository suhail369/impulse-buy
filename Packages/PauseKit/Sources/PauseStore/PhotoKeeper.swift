import Foundation
import PauseCore

/// Writes a photo only when its item is kept, and deletes it when the item is gone.
public actor PhotoKeeper: DecisionSaving {
    private let saver: any DecisionSaving
    private let photos: PhotoFiles
    private var waiting: Data?

    public init(saver: any DecisionSaving, photos: PhotoFiles) {
        self.saver = saver
        self.photos = photos
    }

    /// Shrinks a photo and keeps it in memory until the item is saved. Returns the small version to show.
    public func take(_ photo: Data) throws -> Data {
        let small = try PhotoFiles.shrunk(photo)
        waiting = small
        return small
    }

    public func save(_ decision: Decision) async throws {
        var decision = decision
        let name = decision.photoName
        let isGone = decision.state == .skipped || decision.state == .letGo
        if isGone {
            decision.photoName = nil
        } else if let name, let waiting {
            // Losing a photo is better than losing the hold.
            if (try? photos.write(waiting, as: name)) == nil { decision.photoName = nil } else { self.waiting = nil }
        }
        try await saver.save(decision)
        if isGone, let name { photos.delete(name) }
    }
}
