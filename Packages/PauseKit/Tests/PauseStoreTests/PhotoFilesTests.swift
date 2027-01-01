import CoreGraphics
import Foundation
import ImageIO
import PauseStore
import Testing
import UniformTypeIdentifiers

struct PhotoFilesTests {
    private let folder = temporaryFolder().appending(path: "Photos", directoryHint: .isDirectory)
    private var photos: PhotoFiles { PhotoFiles(folder: folder) }

    private func jpeg(_ width: Int, _ height: Int) -> Data {
        let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        )!
        let data = NSMutableData()
        let file = CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil)!
        let place = [kCGImagePropertyGPSLatitude: 19.07, kCGImagePropertyGPSLatitudeRef: "N"] as [CFString: Any]
        CGImageDestinationAddImage(file, context.makeImage()!, [kCGImagePropertyGPSDictionary: place] as CFDictionary)
        CGImageDestinationFinalize(file)
        return data as Data
    }

    private func properties(_ data: Data) -> [CFString: Any] {
        let source = CGImageSourceCreateWithData(data as CFData, nil)!
        return CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as! [CFString: Any]
    }

    @Test func shrinksAndDropsLocation() throws {
        let original = jpeg(4_000, 3_000)
        #expect(properties(original)[kCGImagePropertyGPSDictionary] != nil)
        let name = try photos.save(original, id: UUID())
        let saved = properties(try Data(contentsOf: photos.url(name)))
        #expect(saved[kCGImagePropertyPixelWidth] as? Int == 1_200)
        #expect(saved[kCGImagePropertyPixelHeight] as? Int == 900)
        #expect(saved[kCGImagePropertyGPSDictionary] == nil)
    }

    @Test func keepsSmallPhotoSize() throws {
        let name = try photos.save(jpeg(800, 600), id: UUID())
        let saved = properties(try Data(contentsOf: photos.url(name)))
        #expect(saved[kCGImagePropertyPixelWidth] as? Int == 800)
        #expect(saved[kCGImagePropertyPixelHeight] as? Int == 600)
    }

    @Test func rejectsNonImage() {
        #expect(throws: (any Error).self) { try photos.save(Data("not a photo".utf8), id: UUID()) }
        #expect((try? FileManager.default.contentsOfDirectory(atPath: folder.path))?.isEmpty ?? true)
    }

    @Test func deleteRemovesTheFile() throws {
        let name = try photos.save(jpeg(80, 60), id: UUID())
        photos.delete(name)
        #expect(!FileManager.default.fileExists(atPath: photos.url(name).path))
    }
}
