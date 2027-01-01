import Foundation

public enum DecisionState: String, Codable, Sendable {
    case holding, skipped, letGo, boughtOnPurpose, boughtAnyway
}

public enum Trigger: String, Codable, CaseIterable, Sendable {
    case excited, bored, stressed, bigSale, newHobby
}

/// One thing someone wanted, from the first pause to the final answer.
public struct Decision: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var title: String
    public var price: Money?
    public var link: URL?
    public var photoName: String?
    public var createdAt: Date
    public var holdEndsAt: Date
    public var state: DecisionState
    public var alreadyOwn: String
    public var wantBefore: Int?
    public var wantAfter: Int?
    public var triggers: Set<Trigger>
    public var decidedAt: Date?
    public var updatedAt: Date

    public init(
        id: UUID = UUID(), title: String = "", price: Money? = nil, link: URL? = nil, photoName: String? = nil,
        createdAt: Date, holdEndsAt: Date, state: DecisionState = .holding, alreadyOwn: String = "",
        wantBefore: Int? = nil, wantAfter: Int? = nil, triggers: Set<Trigger> = [], decidedAt: Date? = nil,
        updatedAt: Date
    ) {
        self.id = id
        self.title = title
        self.price = price
        self.link = link
        self.photoName = photoName
        self.createdAt = createdAt
        self.holdEndsAt = holdEndsAt
        self.state = state
        self.alreadyOwn = alreadyOwn
        self.wantBefore = wantBefore
        self.wantAfter = wantAfter
        self.triggers = triggers
        self.decidedAt = decidedAt
        self.updatedAt = updatedAt
    }

    public func isReady(at now: Date) -> Bool {
        state == .holding && holdEndsAt <= now
    }

    public var displayTitle: String {
        let name = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if !name.isEmpty { return name }
        return link?.shopName ?? String(localized: "Something I spotted", bundle: .module)
    }
}

/// What is known about an item before the pause starts.
public struct CaptureDraft: Equatable, Sendable {
    public var title: String?
    public var price: Money?
    public var link: URL?
    public var photoName: String?

    public init(title: String? = nil, price: Money? = nil, link: URL? = nil, photoName: String? = nil) {
        self.title = title
        self.price = price
        self.link = link
        self.photoName = photoName
    }
}

public protocol DecisionSaving: Sendable {
    func save(_ decision: Decision) async throws
}

extension URL {
    /// The site's host without "www.", such as "amazon.in".
    var shopName: String? {
        guard let host = host()?.lowercased(), !host.isEmpty else { return nil }
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }
}

extension Decision {
    private static let trackingNames: Set<String> = ["tag", "ref", "ref_", "gclid", "fbclid", "igsh", "igshid"]

    /// The same for two links to one product, even when their tracking codes differ.
    /// Nil when the link is only a shop's front page.
    public var linkKey: String? {
        guard let link, let shop = link.shopName,
              let parts = URLComponents(url: link, resolvingAgainstBaseURL: false) else { return nil }
        if let product = Self.productCode(in: parts, shop: shop) { return shop + product }

        // Shops put tracking in the path too: /p/1/ref=home
        var path = parts.path.replacing(/\/ref=.*$/, with: "")
        if path.hasSuffix("/") { path.removeLast() }
        let query = (parts.queryItems ?? [])
            .filter { !$0.name.lowercased().hasPrefix("utm_") && !Self.trackingNames.contains($0.name.lowercased()) }
            .map { "\($0.name)=\($0.value ?? "")" }
            .sorted()
            .joined(separator: "&")
        let page = parts.fragment ?? ""
        if path.isEmpty, query.isEmpty, page.isEmpty { return nil }
        return shop + path + (query.isEmpty ? "" : "?\(query)") + (page.isEmpty ? "" : "#\(page)")
    }

    /// Amazon and Flipkart links carry the product's own code. Everything else in them can change from one visit to the next.
    private static func productCode(in parts: URLComponents, shop: String) -> String? {
        if shop.contains("amazon."), let match = parts.path.firstMatch(of: /\/(?:dp|gp\/product)\/(\w+)/) { return "/dp/\(match.1)" }
        if shop == "flipkart.com", let code = parts.queryItems?.first(where: { $0.name == "pid" })?.value { return "?pid=\(code)" }
        return nil
    }
}
