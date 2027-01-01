import SwiftUI

// Throwaway test app. It exists only to install the share extension.
@main
struct ShareTestApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(alignment: .leading, spacing: 16) {
                Text("Share test").font(.largeTitle.bold())
                Text("1. Open a product in a shop app.\n2. Tap its Share button.\n3. Pick Share test. If it is missing, tap More.\n4. Tap Copy and paste the result into your notes.")
                Text("Nothing is saved or sent by this app, except that it opens the product link to read its title.")
                    .foregroundStyle(.secondary)
                ShareLink(
                    "Try it here first",
                    item: URL(string: "https://example.com")!,
                    message: Text("Noise-cancelling headphones, ₹4,999")
                )
                .buttonStyle(.borderedProminent)
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}
