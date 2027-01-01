import Foundation
import PauseCore
import PauseStore
import Testing

struct PolicyFileTests {
    private let folder = temporaryFolder().appending(path: "Shared", directoryHint: .isDirectory)
    private var file: PolicyFile { PolicyFile(folder: folder) }

    @Test func missingOrDamagedFileGivesStandard() throws {
        #expect(file.load() == .standard)
        try file.save(.standard)
        let saved = try #require(try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil).first)
        try Data("{".utf8).write(to: saved)
        #expect(file.load() == .standard)
    }

    @Test func savesAndLoads() throws {
        var policy = HoldPolicy.standard
        policy.largeFrom = .rupees(2_000)
        try file.save(policy)
        #expect(file.load() == policy)
    }

    @Test func refusesAmountsInTheWrongOrder() throws {
        var policy = HoldPolicy.standard
        policy.largeFrom = .rupees(20_000)
        #expect(throws: PolicyFile.WrongOrder.self) { try file.save(policy) }
        #expect(file.load() == .standard)
    }

    @Test func savedAmountsInTheWrongOrderGiveStandard() throws {
        var policy = HoldPolicy.standard
        policy.largeFrom = .rupees(20_000)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try file.save(.standard)
        let saved = try #require(try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil).first)
        try JSONEncoder().encode(policy).write(to: saved)
        #expect(file.load() == .standard)
    }
}
