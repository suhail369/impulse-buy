import PauseCore
import SwiftUI

/// Where a photo can come from. The share button has neither.
public enum PhotoSource: Sendable {
    case camera, library
}

/// The whole path from the first breath to the goat's answer. The app and the share button both show it.
public struct CaptureFlowView: View {
    private let flow: CaptureFlow
    private let pauseSeconds: Double
    private let photo: Image?
    private let isAddingPhoto: Bool
    private let finishedNote: Text?
    private let photoSources: [PhotoSource]
    private let onAddPhoto: (PhotoSource) -> Void
    private let onClose: () -> Void
    @Environment(\.scenePhase) private var scenePhase

    public init(
        flow: CaptureFlow, pauseSeconds: Double, photo: Image? = nil, isAddingPhoto: Bool = false, finishedNote: Text? = nil,
        photoSources: [PhotoSource] = [], onAddPhoto: @escaping (PhotoSource) -> Void = { _ in }, onClose: @escaping () -> Void
    ) {
        self.flow = flow
        self.pauseSeconds = pauseSeconds
        self.photo = photo
        self.isAddingPhoto = isAddingPhoto
        self.finishedNote = finishedNote
        self.photoSources = photoSources
        self.onAddPhoto = onAddPhoto
        self.onClose = onClose
    }

    public var body: some View {
        Group {
            switch flow.step {
            case .pause:
                PauseView(flow: flow, pauseSeconds: pauseSeconds)
            case .reflect:
                ReflectView(
                    flow: flow, photo: photo, isAddingPhoto: isAddingPhoto, photoSources: photoSources, onAddPhoto: onAddPhoto
                )
            case .decideNow:
                DecideView(
                    title: Text("Still want it?", bundle: .module), decision: flow.decision, photo: photo,
                    saveFailed: flow.saveFailed
                ) { answer in
                    Task { await flow.decide(answer) }
                }
            case .finished:
                FinishedView(
                    decision: flow.decision, note: flow.decision.state == .holding ? finishedNote : nil, onClose: onClose
                )
            }
        }
        .transition(.opacity)
        .animation(.easeInOut(duration: 0.25), value: flow.step)
        // Answers are kept half a second after the last change, and when someone leaves before that.
        .task(id: flow.decision) {
            try? await Task.sleep(for: .seconds(0.5))
            if !Task.isCancelled { await flow.saveProgress() }
        }
        .onChange(of: scenePhase) { if scenePhase != .active { Task { await flow.saveProgress() } } }
        .onDisappear { Task { await flow.saveProgress() } }
    }
}
