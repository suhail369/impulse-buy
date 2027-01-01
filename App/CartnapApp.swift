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

enum AppTab {
    case today, learn, settings
}

struct RootView: View {
    private let services: AppServices
    @State private var model: AppModel
    @State private var capture: Capture?
    @State private var tab: AppTab
    @State private var leftAt: ContinuousClock.Instant?
    /// A new number gives Learn a fresh start, without the pages that were open.
    @State private var learnVisit = 0
    @Environment(\.scenePhase) private var scenePhase

    init(services: AppServices) {
        self.services = services
        let model = AppModel(
            store: services.store, inbox: services.inbox, photos: services.photos, policyFile: services.policyFile,
            reminderCenter: services.reminderCenter, settings: services.settings, now: services.now
        )
        _model = State(initialValue: model)
        _tab = State(initialValue: services.firstTab)
        _capture = State(initialValue: services.startsInCapture ? model.newCapture(services.firstDraft) : nil)
    }

    var body: some View {
        tabs
            #if DEBUG
            .overlay(alignment: .top) {
                if let sample = services.shareSample { ShareSampleButton(kind: sample) }
            }
            .modifier(OpenedLinks(isOn: services.showsOpenedLinks))
            #endif
            .fullScreenCover(item: $capture) { capture in
                CaptureScreen(
                    capture: capture, pauseSeconds: services.pauseSeconds, samplePhoto: services.samplePhoto,
                    onPhotoSaved: model.refresh
                ) {
                    self.capture = nil
                    Task { await model.refresh() }
                }
                #if DEBUG
                .task { await services.skipAhead(capture.flow) }
                #endif
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .background {
                    leftAt = .now
                } else if let leftAt {
                    self.leftAt = nil
                    guard leftAt.duration(to: .now) >= services.returnsToTodayAfter else { return }
                    tab = .today
                    learnVisit += 1
                }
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

    private var tabs: some View {
        TabView(selection: $tab) {
            Tab("Today", systemImage: "sun.max", value: AppTab.today) {
                TodayView(model: model) { capture = model.newCapture() }
            }
            Tab("Learn", systemImage: "book", value: AppTab.learn) {
                LearnView(opening: services.firstPage).id(learnVisit)
            }
            Tab("Settings", systemImage: "slider.horizontal.3", value: AppTab.settings) {
                HoldAmountsView(file: services.policyFile, model: model)
            }
        }
        .tint(Theme.ink)
    }
}
