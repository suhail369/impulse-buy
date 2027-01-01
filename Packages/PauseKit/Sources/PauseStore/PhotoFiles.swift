import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Keeps photos small and without their location.
public struct PhotoFiles: Sendable {
    public struct NotAPhoto: Error {}

    private static let longestSide = 1_200
    private static let quality = 0.8

    private let folder: URL

    public init(folder: URL) {
        self.folder = folder
    }

    /// Returns the file name to keep with the decision.
    public func save(_ data: Data, id: UUID) throws -> String {
        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: Self.longestSide,
        ] as CFDictionary
        let output = NSMutableData()
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let small = CGImageSourceCreateThumbnailAtIndex(source, 0, options),
              let file = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil)
        else { throw NotAPhoto() }
        CGImageDestinationAddImage(file, small, [kCGImageDestinationLossyCompressionQuality: Self.quality] as CFDictionary)
        guard CGImageDestinationFinalize(file) else { throw NotAPhoto() }

        let name = "\(id.uuidString).jpg"
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try (output as Data).write(to: url(name), options: .atomic)
        return name
    }

    public func url(_ name: String) -> URL {
        folder.appending(path: name)
    }

    public func delete(_ name: String) {
        try? FileManager.default.removeItem(at: url(name))
    }
}
