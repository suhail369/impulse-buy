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
        _flow = State(initialValue: Self.newFlow(services))
    }

    private static func newFlow(_ services: AppServices) -> CaptureFlow {
        CaptureFlow(draft: services.firstDraft, policy: .standard, saver: services.store, now: services.now)
    }

    var body: some Scene {
        WindowGroup {
            CaptureFlowView(flow: flow, pauseSeconds: services.pauseSeconds) {
                flow = Self.newFlow(services)
            }
            #if DEBUG
            .task {
                switch services.firstStep {
                case "hold": await flow.hold()
                case "reflected": await flow.hold(); await flow.finishReflecting()
                case "skip": await flow.skip()
                default: break
                }
            }
            #endif
        }
    }
}
