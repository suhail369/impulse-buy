import Foundation
@testable import PauseLearn
import Testing

/// Rules for the words in the articles that ship with the app.
struct ArticleRulesTests {
    private static let all = ArticleHub.allCases.flatMap { ArticleLibrary.builtIn.articles(in: $0) }

    @Test func impulseHubIsComplete() {
        #expect(ArticleLibrary.builtIn.articles(in: .impulseBuying).map(\.title) == [
            "Why we buy on impulse",
            "Why the buzz fades after delivery",
            "Tricks shops use",
            "Why UPI makes spending easy",
            "Why waiting works",
            "What to do in the moment",
            "After a buy you regret",
            "When buying feels out of control",
        ])
    }

    @Test func ocdHubIsComplete() {
        #expect(ArticleLibrary.builtIn.articles(in: .ocd).map(\.title) == [
            "What OCD is and isn’t",
            "Obsessions and compulsions",
            "OCD or impulse buying?",
            "Why checking and reassurance feed it",
            "What helps: talking therapy and medicine",
            "Finding help in India",
        ])
    }

    @Test func helpShowsOnSevenArticles() {
        let ocd = ArticleLibrary.builtIn.articles(in: .ocd).map(\.id)
        #expect(ocd.count == 6)
        #expect(Self.all.filter(\.showsHelp).map(\.id).sorted() == (ocd + ["when-buying-feels-out-of-control"]).sorted())
    }

    @Test(arguments: ArticleLibrary.builtIn.articles(in: .ocd))
    func ocdNeverSuggestsThePause(article: Article) {
        #expect(article.tryThis == nil)
        #expect(["Hold it", "on hold", "I’m tempted", "Skip it"].filter(article.says).isEmpty)
    }

    /// Official pages give different long numbers, so only 14416 is shown.
    @Test(arguments: all)
    func givesOnlyTheShortNumber(article: Article) {
        #expect(!article.says("1-800") && !article.says("1800"))
    }

    @Test func idsMatchFileNames() {
        let names = ArticleLibrary.builtInFiles.map { $0.deletingPathExtension().lastPathComponent }
        #expect(Self.all.map(\.id).sorted() == names.sorted())
        #expect(Set(Self.all.map(\.id)).count == Self.all.count)
    }

    @Test(arguments: all)
    func takesTwoOrThreeMinutes(article: Article) {
        #expect((2...3).contains(article.minutes), "\(article.wordCount) words")
    }

    @Test(arguments: all)
    func hasSecureSources(article: Article) {
        #expect(!article.sources.isEmpty)
        #expect(article.sources.allSatisfy { $0.url.scheme == "https" && $0.url.host() != nil })
    }

    @Test(arguments: all)
    func neverSaysAddiction(article: Article) {
        #expect(!article.says("addict"))
    }

    @Test(arguments: all)
    func healthWordsOnlyWithHelp(article: Article) {
        let words = ["therapy", "therapist", "treatment", "medicine"].filter(article.says)
        #expect(article.showsHelp || words.isEmpty, "\(words)")
    }
}

extension Article {
    /// Whether the title or the text contains these words, in any case.
    func says(_ words: String) -> Bool {
        ([title] + texts).contains { $0.localizedCaseInsensitiveContains(words) }
    }
}
