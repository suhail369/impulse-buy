import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// A blank photo with a location in it, like one from a phone camera.
func jpeg(_ width: Int, _ height: Int) -> Data {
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
