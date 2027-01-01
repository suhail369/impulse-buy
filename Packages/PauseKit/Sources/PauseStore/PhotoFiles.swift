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

    public static func name(for id: UUID) -> String {
        "\(id.uuidString).jpg"
    }

    /// Returns the file name to keep with the decision.
    public func save(_ data: Data, id: UUID) throws -> String {
        let name = Self.name(for: id)
        try write(Self.shrunk(data), as: name)
        return name
    }

    /// A small JPEG with nothing but the picture in it.
    public static func shrunk(_ data: Data) throws -> Data {
        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: longestSide,
        ] as CFDictionary
        let output = NSMutableData()
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let small = CGImageSourceCreateThumbnailAtIndex(source, 0, options),
              let file = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil)
        else { throw NotAPhoto() }
        CGImageDestinationAddImage(file, small, [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary)
        guard CGImageDestinationFinalize(file) else { throw NotAPhoto() }
        return output as Data
    }

    func write(_ small: Data, as name: String) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try small.write(to: url(name), options: .atomic)
    }

    public func url(_ name: String) -> URL {
        folder.appending(path: name)
    }

    public func delete(_ name: String) {
        try? FileManager.default.removeItem(at: url(name))
    }
}
