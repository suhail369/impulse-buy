import PauseLearn
import PauseUI
import SwiftUI

/// One article. It knows nothing but the article, and it saves nothing about the reading.
struct ArticleView: View {
    let article: Article

    var body: some View {
        FillingScreen(background: Theme.page) {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(verbatim: article.title)
                        .cartnapText(.title)
                        .accessibilityAddTraits(.isHeader)
                    Text("\(article.hub.name) · \(article.minutes) min")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Theme.inkMuted)
                        .accessibilityLabel(Text("\(article.hub.name), \(Text("\(article.minutes) minutes"))"))
                }
                Text(verbatim: article.lead).font(.body.weight(.semibold))
                ForEach(article.sections, id: \.self, content: section)
                if let tryThis = article.tryThis { TryThisCard(text: tryThis) }
                if article.showsHelp {
                    reminder.font(.body.weight(.semibold))
                    HelpCard()
                }
                sources
                foot
            }
            .keepsFullHeight()
            .foregroundStyle(Theme.ink)
        }
        .navigationTitle(Text(verbatim: article.title))
        .toolbar(removing: .title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func section(_ section: Article.Section) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            heading(Text(verbatim: section.heading))
            ForEach(section.parts, id: \.self) { part in
                switch part {
                case .text(let text): Text(verbatim: text).font(.body)
                case .points(let points): PointList(points: points)
                }
            }
        }
    }

    private func heading(_ text: Text) -> some View {
        text
            .cartnapText(.heading)
            .accessibilityAddTraits(.isHeader)
    }

    private var reminder: Text {
        article.hub == .ocd
            ? Text("Cartnap can’t diagnose or treat OCD, and this article doesn’t replace a doctor.")
            : Text("Cartnap can’t diagnose or treat this, and this article doesn’t replace a doctor.")
    }

    private var sources: some View {
        VStack(alignment: .leading, spacing: 0) {
            heading(Text("Sources"))
            ForEach(Array(article.sources.enumerated()), id: \.offset) { SourceRow(number: $0.offset + 1, source: $0.element) }
        }
    }

    private var foot: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Facts last checked \(article.checkedText)")
            if let name = article.reviewedBy {
                Text("Read by \(name)")
            } else if article.showsHelp {
                Text("Not yet read by a mental health professional")
            }
        }
        .font(.subheadline.weight(.medium))
        .foregroundStyle(Theme.inkMuted)
    }
}

private struct PointList: View {
    let points: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(points, id: \.self) { point in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(verbatim: "•").fontWeight(.semibold).accessibilityHidden(true)
                    Text(verbatim: point)
                }
            }
        }
        .font(.body)
    }
}

private struct TryThisCard: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Try this")
                .cartnapText(.heading)
                .accessibilityAddTraits(.isHeader)
            Text(verbatim: text).font(.body)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 18)
        .padding(.horizontal, 20)
        .background(Theme.fieldSoft, in: RoundedRectangle(cornerRadius: Theme.cardCorner))
    }
}

private struct SourceRow: View {
    let number: Int
    let source: Article.Source

    var body: some View {
        Link(destination: source.url) {
            HStack(spacing: 12) {
                Text(number, format: .number).fontWeight(.semibold)
                Text(verbatim: source.title)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "arrow.up.right").foregroundStyle(Theme.inkMuted)
            }
            .font(.body)
            .foregroundStyle(Theme.ink)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Source \(number), \(source.title)"))
        .accessibilityHint(Text("Opens in your browser"))
    }
}
