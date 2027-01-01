import Foundation
import PauseLearn
import Testing

struct LibraryTests {
    private let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)

    @Test func readsTextAndPoints() throws {
        let article = try sample(parts: #"["One", ["x", "y"]]"#)
        #expect(article.sections.first?.parts == [.text("One"), .points(["x", "y"])])
    }

    @Test func damagedFileIsSkipped() throws {
        let library = ArticleLibrary(files: [try file("sample", json()), try file("broken", #"{"id":"#)])
        #expect(library.articles(in: .impulseBuying).map(\.id) == ["sample"])
        #expect(library.unreadable == ["broken.json"])
    }

    @Test func articlesComeInOrder() throws {
        let files = [try file("second", json(id: "second", order: 2)), try file("first", json(id: "first", order: 1))]
        #expect(ArticleLibrary(files: files).articles(in: .impulseBuying).map(\.id) == ["first", "second"])
        #expect(ArticleLibrary(files: files).article("second")?.order == 2)
        #expect(ArticleLibrary(files: files).articles(in: .ocd).isEmpty)
    }

    @Test(arguments: [(200, 1), (201, 2), (400, 2), (401, 3)])
    func minutesRoundUp(words: Int, minutes: Int) throws {
        // The lead "Lead", the heading "Heading" and "Try" are three of the words.
        let text = Array(repeating: "word", count: words - 3).joined(separator: " ")
        let article = try sample(parts: "[\"\(text)\"]", more: #""tryThis": "Try","#)
        #expect(article.wordCount == words)
        #expect(article.minutes == minutes)
    }

    @Test func ocdAlwaysShowsHelp() throws {
        #expect(try sample(hub: "ocd").showsHelp)
        #expect(try !sample(hub: "impulse-buying").showsHelp)
        #expect(try sample(hub: "impulse-buying", more: #""showsHelp": true,"#).showsHelp)
    }

    @Test(arguments: ["America/Los_Angeles", "Asia/Kolkata", "Pacific/Auckland"])
    func dateIsTheSameEverywhere(zone: String) throws {
        let before = NSTimeZone.default
        defer { NSTimeZone.default = before }
        NSTimeZone.default = try #require(TimeZone(identifier: zone))
        #expect(try sample().checkedText == "1 January 2027")
    }

    @Test func builtInArticlesAllRead() {
        #expect(ArticleLibrary.builtIn.unreadable.isEmpty)
        #expect(ArticleLibrary.builtIn.article("why-waiting-works") != nil)
        #expect(ArticleLibrary.builtIn.article("why-checking-and-reassurance-feed-it") != nil)
    }

    private func sample(hub: String = "impulse-buying", parts: String = #"["One"]"#, more: String = "") throws -> Article {
        let library = ArticleLibrary(files: [try file("sample", json(hub: hub, parts: parts, more: more))])
        return try #require(library.article("sample"))
    }

    private func json(
        id: String = "sample", hub: String = "impulse-buying", order: Int = 1, parts: String = #"["One"]"#, more: String = ""
    ) -> String {
        """
        {"id": "\(id)", "hub": "\(hub)", "order": \(order), "title": "Title", "lead": "Lead", \(more)
        "sections": [{"heading": "Heading", "parts": \(parts)}],
        "sources": [{"title": "Source", "url": "https://example.com"}], "checkedOn": "2027-01-01"}
        """
    }

    private func file(_ name: String, _ text: String) throws -> URL {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appending(path: name + ".json")
        try Data(text.utf8).write(to: file)
        return file
    }
}
