import PauseCore
import PauseStore
import PauseUI
import SwiftUI

/// One item being caught, and the photo that may go with it.
struct Capture: Identifiable {
    let id = UUID()
    let flow: CaptureFlow
    let photos: PhotoKeeper
}

/// The pause and questions, as the app shows them.
struct CaptureScreen: View {
    let capture: Capture
    let pauseSeconds: Double
    var samplePhoto: (@Sendable () async throws -> Data?)?
    /// The photo can be saved after this screen has closed.
    let onPhotoSaved: () async -> Void
    let onClose: () -> Void

    @State private var photo: Image?
    @State private var photoSource: PhotoSource?
    @State private var isAddingPhoto = false

    var body: some View {
        CaptureFlowView(
            flow: capture.flow, pauseSeconds: pauseSeconds, photo: photo, isAddingPhoto: isAddingPhoto,
            photoSources: PhotoCapture.sources, onAddPhoto: { photoSource = $0 }, onClose: onClose
        )
        .modifier(PhotoCapture(source: $photoSource, isAdding: $isAddingPhoto, sample: samplePhoto) { original in
            let small = try await capture.photos.take(original)
            photo = UIImage(data: small).map(Image.init(uiImage:))
            await capture.flow.addPhoto(named: PhotoFiles.name(for: capture.flow.decision.id))
            await onPhotoSaved()
        })
    }
}
