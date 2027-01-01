import PauseUI
import SwiftUI

/// India's mental health line. On every OCD page, and on the article about buying that feels out of control.
struct HelpCard: View {
    private static let line = URL(string: "tel:14416")!
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Talk to someone today")
                    .cartnapText(.heading)
                    .accessibilityAddTraits(.isHeader)
                Text("Tele MANAS is India’s mental health line. Free, day and night, in many languages.").font(.body)
            }
            PrimaryButton(Text("Call 14416"), symbol: "phone") { openURL(Self.line) }
        }
        .padding(20)
        .background(Theme.fieldSoft, in: RoundedRectangle(cornerRadius: Theme.cardCorner))
    }
}
