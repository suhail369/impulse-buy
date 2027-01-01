import PauseCore
import PauseUI
import SwiftUI

@main
struct CartnapApp: App {
    private let services: AppServices
    @State private var flow: CaptureFlow

    init() {
        let services = AppServices.live()
        self.services = services
        _flow = State(initialValue: CaptureFlow(
            draft: services.firstDraft, policy: .standard, saver: services.store, now: services.now
        ))
    }

    var body: some Scene {
        WindowGroup {
            PauseView(flow: flow, pauseSeconds: services.pauseSeconds)
        }
    }
}
