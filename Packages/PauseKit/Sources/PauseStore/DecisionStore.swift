import Foundation
import PauseCore
import SwiftData

public protocol DecisionStore: DecisionSaving {
    /// Everything still on hold, soonest to end first.
    func holding() async throws -> [Decision]
    func all() async throws -> [Decision]
}

enum SchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] { [DecisionRecord.self] }

    /// The columns are only what we search by. The whole decision is in `payload`.
    @Model
    final class DecisionRecord {
        @Attribute(.unique) var id: UUID
        var stateRaw: String
        var holdEndsAt: Date
        var updatedAt: Date
        var payload: Data

        init(_ decision: Decision) throws {
            id = decision.id
            stateRaw = decision.state.rawValue
            holdEndsAt = decision.holdEndsAt
            updatedAt = decision.updatedAt
            payload = try JSONEncoder().encode(decision)
        }

        func update(with decision: Decision) throws {
            payload = try JSONEncoder().encode(decision)
            stateRaw = decision.state.rawValue
            holdEndsAt = decision.holdEndsAt
            updatedAt = decision.updatedAt
        }
    }
}

/// Saves decisions on the phone. Only the app opens this, never the share button.
@ModelActor
public actor SwiftDataDecisionStore: DecisionStore {
    private typealias Record = SchemaV1.DecisionRecord

    /// Pass nil to keep everything in memory.
    public static func open(at url: URL?) throws -> SwiftDataDecisionStore {
        let schema = Schema(versionedSchema: SchemaV1.self)
        let configuration = if let url {
            ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        } else {
            ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        }
        return SwiftDataDecisionStore(modelContainer: try ModelContainer(for: schema, configurations: configuration))
    }

    /// Ignores a copy that is older than the one already saved, and never puts a decided item back on hold.
    public func save(_ decision: Decision) throws {
        let id = decision.id
        let existing = try modelContext.fetch(FetchDescriptor<Record>(predicate: #Predicate { $0.id == id })).first
        if let existing {
            guard existing.updatedAt <= decision.updatedAt else { return }
            if decision.state == .holding, existing.stateRaw != DecisionState.holding.rawValue { return }
            try existing.update(with: decision)
        } else {
            modelContext.insert(try Record(decision))
        }
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }

    public func holding() throws -> [Decision] {
        let holding = DecisionState.holding.rawValue
        return try decisions(FetchDescriptor<Record>(
            predicate: #Predicate { $0.stateRaw == holding }, sortBy: [SortDescriptor(\.holdEndsAt)]
        ))
    }

    public func all() throws -> [Decision] {
        try decisions(FetchDescriptor<Record>(sortBy: [SortDescriptor(\.updatedAt)]))
    }

    private func decisions(_ request: FetchDescriptor<Record>) throws -> [Decision] {
        try modelContext.fetch(request).map { try JSONDecoder().decode(Decision.self, from: $0.payload) }
    }
}
