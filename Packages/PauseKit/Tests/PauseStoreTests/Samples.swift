import Foundation
import PauseCore

/// Fixed moments, in hours from a whole second, so dates compare exactly after saving.
func hour(_ hours: Double) -> Date { Date(timeIntervalSinceReferenceDate: 820_000_000 + hours * 3_600) }

func held(_ title: String, id: UUID = UUID(), link: String? = nil, from start: Double = 0, to end: Double = 24) -> Decision {
    Decision(
        id: id, title: title, link: link.flatMap(URL.init(string:)),
        createdAt: hour(start), holdEndsAt: hour(end), updatedAt: hour(start)
    )
}

func temporaryFolder() -> URL {
    let folder = FileManager.default.temporaryDirectory.appending(path: "cartnap-\(UUID())", directoryHint: .isDirectory)
    try! FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    return folder
}
