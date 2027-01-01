import Foundation
import PauseCore

/// The folder where the share button leaves items for the app, one file each.
public struct Inbox: DecisionSaving {
    private let folder: URL

    public init(folder: URL) {
        self.folder = folder
    }

    public func save(_ decision: Decision) async throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try JSONEncoder().encode(decision).write(to: file(decision.id), options: .atomic)
    }

    /// Everything readable, oldest first. Damaged files are moved aside so they never block the rest.
    public func waiting() -> [Decision] {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        return files.filter { $0.pathExtension == "json" }.compactMap { file in
            guard let data = try? Data(contentsOf: file) else { return nil }
            guard let decision = try? JSONDecoder().decode(Decision.self, from: data) else {
                moveAside(file)
                return nil
            }
            return decision
        }.sorted { $0.createdAt < $1.createdAt }
    }

    public func remove(_ id: UUID) {
        try? FileManager.default.removeItem(at: file(id))
    }

    private func file(_ id: UUID) -> URL {
        folder.appending(path: "\(id.uuidString).json")
    }

    private func moveAside(_ file: URL) {
        let unreadable = folder.appending(path: "unreadable", directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: unreadable, withIntermediateDirectories: true)
        let target = unreadable.appending(path: file.lastPathComponent)
        try? FileManager.default.removeItem(at: target)
        try? FileManager.default.moveItem(at: file, to: target)
    }
}
