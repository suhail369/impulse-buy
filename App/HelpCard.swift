import PauseUI
import SwiftUI

/// India's mental health line. On every OCD page, and on the article about buying that feels out of control.
struct HelpCard: View {
    private static let line = URL(string: "tel:14416")!
    @Environment(\.openURL) private var openURL
    @State private var callFailed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Talk to someone today")
                    .cartnapText(.heading)
                    .accessibilityAddTraits(.isHeader)
                Text("Tele MANAS is India’s mental health line. Free, day and night, in many languages.").font(.body)
            }
            PrimaryButton(Text("Call 14416"), symbol: "phone", action: call)
            if callFailed {
                Text("This phone can’t start the call. Dial 14416 from any phone.").font(.body.weight(.semibold))
            }
        }
        .padding(20)
        .background(Theme.fieldSoft, in: RoundedRectangle(cornerRadius: Theme.cardCorner))
    }

    private func call() {
        openURL(Self.line) { started in
            callFailed = !started
            guard !started else { return }
            AccessibilityNotification.Announcement(String(localized: "This phone can’t start the call. Dial 14416 from any phone.")).post()
        }
    }
}
