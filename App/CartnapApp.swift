import PauseCore
import PauseUI
import SwiftUI

@main
struct CartnapApp: App {
    @State private var services = AppServices.live()

    var body: some Scene {
        WindowGroup {
            RootView(services: services)
        }
    }
}

struct RootView: View {
    private struct Capture: Identifiable {
        let id = UUID()
        let flow: CaptureFlow
    }

    private let services: AppServices
    @State private var model: AppModel
    @State private var capture: Capture?
    @Environment(\.scenePhase) private var scenePhase

    init(services: AppServices) {
        self.services = services
        let model = AppModel(
            store: services.store, inbox: services.inbox, photos: services.photos,
            reminderCenter: services.reminderCenter, settings: services.settings, now: services.now
        )
        _model = State(initialValue: model)
        _capture = State(initialValue: services.startsInCapture ? Capture(flow: model.newCapture(services.firstDraft)) : nil)
    }

    var body: some View {
        TodayView(model: model) { capture = Capture(flow: model.newCapture()) }
            #if DEBUG
            .overlay(alignment: .top) {
                if let sample = services.shareSample { ShareSampleButton(kind: sample) }
            }
            #endif
            .fullScreenCover(item: $capture) { capture in
                CaptureFlowView(flow: capture.flow, pauseSeconds: services.pauseSeconds) {
                    self.capture = nil
                    Task { await model.refresh() }
                }
                #if DEBUG
                .task { await services.skipAhead(capture.flow) }
                #endif
            }
            .task(id: scenePhase) {
                guard scenePhase == .active else { return }
                #if DEBUG
                await services.addTestItems()
                #endif
                // Checked every minute, so an item becomes ready while the list is open.
                while !Task.isCancelled {
                    await model.refresh()
                    try? await Task.sleep(for: .seconds(60))
                }
            }
    }
}
