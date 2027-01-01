import PauseCore
import PauseUI
import SwiftUI

/// Opens from a ready item, then shows what the goat thinks of the answer.
struct DecideScreen: View {
    let model: AppModel
    let decision: Decision
    let onClose: () -> Void

    @State private var wantNow: Int?
    @State private var answer: DecisionState?
    @State private var saveFailed = false

    var body: some View {
        Group {
            if let answer {
                FinishedView(decision: decided(as: answer), onClose: onClose)
                    .navigationBarBackButtonHidden()
            } else {
                StoredPhoto(file: model.photoFile(of: decision)) { photo in
                    DecideView(
                        title: Text("You waited. Still want it?"), decision: decision, photo: photo, wantNow: $wantNow,
                        saveFailed: saveFailed
                    ) { state in
                        Task {
                            saveFailed = await !model.decide(decision, as: state, wantAfter: wantNow)
                            if !saveFailed { answer = state }
                        }
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
    }

    private func decided(as state: DecisionState) -> Decision {
        var decided = decision
        decided.state = state
        return decided
    }
}
