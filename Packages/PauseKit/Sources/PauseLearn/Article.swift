import Foundation

public enum ArticleHub: String, Codable, CaseIterable, Sendable {
    case impulseBuying = "impulse-buying"
    case ocd
}

/// One short read. Each article is a file in `Resources`, so its text is not in a String Catalog.
public struct Article: Decodable, Identifiable, Hashable, Sendable {
    /// A paragraph, or a list of points. In the file, a string or a list of strings.
    public enum Part: Decodable, Hashable, Sendable {
        case text(String)
        case points([String])

        public init(from decoder: any Decoder) throws {
            let value = try decoder.singleValueContainer()
            if let text = try? value.decode(String.self) {
                self = .text(text)
            } else {
                self = .points(try value.decode([String].self))
            }
        }

        var texts: [String] {
            switch self {
            case .text(let text): [text]
            case .points(let points): points
            }
        }
    }

    public struct Section: Decodable, Hashable, Sendable {
        public let heading: String
        public let parts: [Part]
    }

    public struct Source: Decodable, Hashable, Sendable {
        public let title: String
        public let url: URL
    }

    private enum CodingKeys: String, CodingKey {
        case id, hub, order, title, lead, sections, tryThis, sources, checkedOn, reviewedBy
        case asksForHelp = "showsHelp"
    }

    /// Same as the file name.
    public let id: String
    public let hub: ArticleHub
    /// From 1, within the hub.
    public let order: Int
    public let title: String
    public let lead: String
    public let sections: [Section]
    public let tryThis: String?
    public let sources: [Source]
    public let checkedOn: Date
    /// Missing until a mental health professional has read the article.
    public let reviewedBy: String?
    private let asksForHelp: Bool?

    /// Whether the page needs the help line and the doctor reminder. An OCD article cannot leave them out.
    public var showsHelp: Bool { hub == .ocd || asksForHelp == true }

    /// Everything you read on the page, without the title and the sources.
    public var texts: [String] {
        [lead] + sections.flatMap { [$0.heading] + $0.parts.flatMap(\.texts) } + [tryThis].compactMap(\.self)
    }

    public var wordCount: Int {
        texts.map { $0.split(whereSeparator: \.isWhitespace).count }.reduce(0, +)
    }

    /// At 200 words a minute, rounded up.
    public var minutes: Int { (wordCount + 199) / 200 }

    /// The same day in every time zone.
    public var checkedText: String { checkedOn.formatted(Self.checkedStyle) }

    static let checkedStyle = Date.FormatStyle(date: .long, time: .omitted, locale: Locale(identifier: "en_GB"), timeZone: .gmt)
}
