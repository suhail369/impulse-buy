import Foundation
import PauseCore

/// The person's own amounts, in the shared folder so the share button uses them too.
public struct PolicyFile: Sendable {
    public struct WrongOrder: Error {}

    private let folder: URL
    private var file: URL { folder.appending(path: "hold-amounts.json") }

    public init(folder: URL) {
        self.folder = folder
    }

    /// The standard amounts when nothing usable is saved.
    public func load() -> HoldPolicy {
        guard let data = try? Data(contentsOf: file), let policy = try? JSONDecoder().decode(HoldPolicy.self, from: data), policy.isValid
        else { return .standard }
        return policy
    }

    public func save(_ policy: HoldPolicy) throws {
        guard policy.isValid else { throw WrongOrder() }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try JSONEncoder().encode(policy).write(to: file, options: .atomic)
    }
}
