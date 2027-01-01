import AVFoundation
import PauseUI
import PhotosUI
import SwiftUI
import UIKit

/// Opens the camera or Apple's photo picker. The picker needs no permission, because it hands over only the chosen photo.
struct PhotoCapture: ViewModifier {
    /// Set this to open one. It goes back to nothing at once.
    @Binding var source: PhotoSource?
    /// True from the choice until the photo is saved. A photo from iCloud can take a while.
    @Binding var isAdding: Bool
    /// UI tests use this instead of opening the picker.
    var sample: (@Sendable () async throws -> Data?)?
    let onPhoto: (Data) async throws -> Void

    @State private var isTaking = false
    @State private var isChoosing = false
    @State private var didFail = false
    @State private var chosen: PhotosPickerItem?

    func body(content: Content) -> some View {
        content
            .onChange(of: source) {
                guard let source else { return }
                self.source = nil
                Task { await open(source) }
            }
            .photosPicker(isPresented: $isChoosing, selection: $chosen, matching: .images)
            .onChange(of: chosen) {
                guard let chosen else { return }
                self.chosen = nil
                use { try await chosen.loadTransferable(type: Data.self) }
            }
            .fullScreenCover(isPresented: $isTaking) {
                Camera { photo in
                    isTaking = false
                    if let photo { use { photo.jpegData(compressionQuality: 0.9) } }
                }
                .ignoresSafeArea()
            }
            .alert(Text("I can’t open that photo"), isPresented: $didFail) {} message: {
                Text("Your item is still on hold. Try another photo.")
            }
    }

    /// The camera is left out when there is none, or when permission was refused.
    static var sources: [PhotoSource] {
        let permission = AVCaptureDevice.authorizationStatus(for: .video)
        let canTakePhoto = UIImagePickerController.isSourceTypeAvailable(.camera) && permission != .denied && permission != .restricted
        return canTakePhoto ? [.camera, .library] : [.library]
    }

    private func open(_ source: PhotoSource) async {
        if source == .camera, await AVCaptureDevice.requestAccess(for: .video) {
            isTaking = true
        } else if let sample {
            use(sample)
        } else {
            isChoosing = true
        }
    }

    private func use(_ load: @escaping () async throws -> Data?) {
        Task {
            isAdding = true
            defer { isAdding = false }
            do {
                guard let photo = try await load() else { throw CocoaError(.fileReadCorruptFile) }
                try await onPhoto(photo)
            } catch {
                didFail = true
            }
        }
    }
}

private struct Camera: UIViewControllerRepresentable {
    /// Called with nothing when the person cancels.
    let onFinish: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let camera = UIImagePickerController()
        camera.sourceType = .camera
        camera.delegate = context.coordinator
        return camera
    }

    func updateUIViewController(_ camera: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        private let onFinish: (UIImage?) -> Void

        init(onFinish: @escaping (UIImage?) -> Void) { self.onFinish = onFinish }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            onFinish(info[.originalImage] as? UIImage)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { onFinish(nil) }
    }
}

/// Loads an item's photo from its file, if it has one.
struct StoredPhoto<Content: View>: View {
    let file: URL?
    @ViewBuilder let content: (Image?) -> Content
    @State private var photo: Image?

    var body: some View {
        content(photo).task(id: file) {
            guard let file else { return photo = nil }
            photo = await UIImage(contentsOfFile: file.path)?.byPreparingForDisplay().map(Image.init(uiImage:))
        }
    }
}
