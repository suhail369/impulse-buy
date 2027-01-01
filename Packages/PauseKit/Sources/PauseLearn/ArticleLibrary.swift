import Foundation

/// The articles that ship with the app. One damaged file never hides the others.
public struct ArticleLibrary: Sendable {
    /// Read the first time somebody asks for it, so opening the app does not wait for it.
    public static let builtIn = ArticleLibrary(files: builtInFiles)
    static var builtInFiles: [URL] { Bundle.module.urls(forResourcesWithExtension: "json", subdirectory: nil) ?? [] }

    /// Names of the files that could not be read.
    public let unreadable: [String]
    private let articles: [Article]

    public init(files: [URL]) {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            try Date(decoder.singleValueContainer().decode(String.self), strategy: .iso8601.year().month().day())
        }
        var articles: [Article] = []
        var unreadable: [String] = []
        for file in files {
            if let data = try? Data(contentsOf: file), let article = try? decoder.decode(Article.self, from: data) {
                articles.append(article)
            } else {
                unreadable.append(file.lastPathComponent)
            }
        }
        self.articles = articles.sorted { $0.order < $1.order }
        self.unreadable = unreadable
    }

    public func articles(in hub: ArticleHub) -> [Article] {
        articles.filter { $0.hub == hub }
    }

    public func article(_ id: String) -> Article? {
        articles.first { $0.id == id }
    }
}
