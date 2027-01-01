import Foundation

/// Works out the name, price and link from whatever a shop app shares.
public enum CaptureParser {
    private static let longestTitle = 120

    public static func draft(texts: [String], links: [URL]) -> CaptureDraft {
        let found = texts.flatMap(webLinks(in:))
        return CaptureDraft(
            title: texts.lazy.compactMap(title(in:)).first,
            price: PriceParser.found(in: texts.joined(separator: "\n")),
            link: (links + found).first { ["http", "https"].contains($0.scheme?.lowercased()) }
        )
    }

    private static func webLinks(in text: String) -> [URL] {
        text.matches(of: /(?i)https?:\/\/\S+/).compactMap { match in
            URL(string: match.output.trimmingCharacters(in: CharacterSet(charactersIn: ".,;:!?)]}>\"'")))
        }
    }

    private static func title(in text: String) -> String? {
        let withoutLinks = text.replacing(/(?i)https?:\/\/\S+/, with: " ")
        for line in PriceParser.removingPrices(from: withoutLinks).split(whereSeparator: \.isNewline) {
            let words = line.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            let name = words.trimmingCharacters(in: CharacterSet(charactersIn: " -–—|:;,.!•("))
            if !name.isEmpty {
                return String(name.prefix(longestTitle)).trimmingCharacters(in: .whitespaces)
            }
        }
        return nil
    }
}
