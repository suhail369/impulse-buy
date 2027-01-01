import PauseCore
import SwiftUI

/// The whole path from the first breath to the goat's answer. The app and the share button both show it.
public struct CaptureFlowView: View {
    private let flow: CaptureFlow
    private let pauseSeconds: Double
    private let photo: Image?
    private let finishedNote: Text?
    private let onAddPhoto: (() -> Void)?
    private let onClose: () -> Void

    public init(
        flow: CaptureFlow, pauseSeconds: Double, photo: Image? = nil, finishedNote: Text? = nil,
        onAddPhoto: (() -> Void)? = nil, onClose: @escaping () -> Void
    ) {
        self.flow = flow
        self.pauseSeconds = pauseSeconds
        self.photo = photo
        self.finishedNote = finishedNote
        self.onAddPhoto = onAddPhoto
        self.onClose = onClose
    }

    public var body: some View {
        Group {
            switch flow.step {
            case .pause:
                PauseView(flow: flow, pauseSeconds: pauseSeconds)
            case .reflect:
                ReflectView(flow: flow, photo: photo, onAddPhoto: onAddPhoto)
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
    }
}
