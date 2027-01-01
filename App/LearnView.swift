import PauseLearn
import PauseUI
import SwiftUI

/// Short articles in two hubs. Nothing here knows the store or the settings, so it cannot record what someone reads.
struct LearnView: View {
    @State private var path: NavigationPath

    /// `page` is the id of an article or a hub. Only tests and screenshots use it: Cartnap never reopens what someone was reading.
    init(opening page: String? = nil) {
        var path = NavigationPath()
        if let hub = page.flatMap(ArticleHub.init) {
            path.append(hub)
        } else if let article = page.flatMap(ArticleLibrary.builtIn.article) {
            path.append(article.hub)
            path.append(article)
        }
        _path = State(initialValue: path)
    }

    var body: some View {
        NavigationStack(path: $path) {
            FillingScreen(background: Theme.page) {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Learn")
                            .cartnapText(.title)
                            .accessibilityAddTraits(.isHeader)
                        Text("Short reads with their sources. Cartnap never records what you read.")
                            .font(.body)
                            .foregroundStyle(Theme.inkMuted)
                    }
                    ForEach(ArticleHub.allCases, id: \.self) { HubCard(hub: $0) }
                }
                .keepsFullHeight()
                .foregroundStyle(Theme.ink)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ArticleHub.self) { HubView(hub: $0) }
            .navigationDestination(for: Article.self) { ArticleView(article: $0) }
        }
        .tint(Theme.ink)
    }
}

extension ArticleHub {
    var name: Text {
        switch self {
        case .impulseBuying: Text("Impulse buying")
        case .ocd: Text("OCD")
        }
    }

    fileprivate var summary: Text {
        switch self {
        case .impulseBuying: Text("Why it happens, and what helps")
        case .ocd: Text("What it is, what helps and where to find help")
        }
    }

    fileprivate var count: Text { Text("\(ArticleLibrary.builtIn.articles(in: self).count) articles") }
}

private struct HubCard: View {
    let hub: ArticleHub
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        NavigationLink(value: hub) {
            VStack(alignment: .leading, spacing: 2) {
                hub.name.cartnapText(.title)
                hub.summary.font(.body)
                HStack(alignment: .bottom, spacing: 8) {
                    hub.count
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 20)
                        .padding(.bottom, 20)
                    if showsGoat { GoatView(.suspicious).frame(width: 168) }
                }
            }
            .multilineTextAlignment(.leading)
            .foregroundStyle(Theme.ink)
            .padding(.top, 18)
            .padding(.leading, 20)
            .padding(.trailing, showsGoat ? 8 : 20)
            .background(hub == .impulseBuying ? Theme.field : Theme.surface, in: RoundedRectangle(cornerRadius: Theme.cardCorner))
            .contentShape(RoundedRectangle(cornerRadius: Theme.cardCorner))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("\(hub.name), \(hub.count)"))
        .accessibilityHint(hub.summary)
    }

    /// Never next to OCD: a health condition is not a joke.
    private var showsGoat: Bool { hub == .impulseBuying && !textSize.isAccessibilitySize }
}

private struct HubView: View {
    let hub: ArticleHub
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        FillingScreen(background: Theme.page) {
            VStack(alignment: .leading, spacing: 20) {
                switch hub {
                case .impulseBuying:
                    header
                    rows
                case .ocd:
                    VStack(alignment: .leading, spacing: 4) {
                        title
                        Text("OCD is a health condition, not a bad habit. With the right help, people can manage it and live full lives.")
                            .font(.body)
                    }
                    HelpCard()
                    rows
                    Text("Cartnap can’t diagnose or treat OCD. If you think you may have it, talk to a doctor.").font(.body)
                }
            }
            .keepsFullHeight()
            .foregroundStyle(Theme.ink)
        }
        .navigationTitle(hub.name)
        .toolbar(removing: .title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var title: some View {
        hub.name
            .cartnapText(.title)
            .accessibilityAddTraits(.isHeader)
    }

    private var header: some View {
        HStack(alignment: .bottom, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                title
                hub.summary.font(.body)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 20)
            if !textSize.isAccessibilitySize {
                // Reaches up beside the back button.
                GoatView(.suspicious).frame(width: 162).padding(.top, -48)
            }
        }
        .padding(.leading, 24)
        .padding(.trailing, textSize.isAccessibilitySize ? 24 : 12)
        .background(alignment: .bottom) {
            // Runs far above the screen, so pulling the list down never shows a gap.
            UnevenRoundedRectangle(bottomLeadingRadius: 32, bottomTrailingRadius: 32)
                .fill(Theme.field)
                .padding(.top, -800)
        }
        .padding(.horizontal, -24)
    }

    private var rows: some View {
        VStack(spacing: 10) {
            ForEach(ArticleLibrary.builtIn.articles(in: hub)) { ArticleRow(article: $0) }
        }
    }
}

private struct ArticleRow: View {
    let article: Article

    var body: some View {
        NavigationLink(value: article) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: article.title).font(.body.weight(.semibold)).foregroundStyle(Theme.ink)
                    Text("\(article.minutes) min").font(.subheadline.weight(.medium)).foregroundStyle(Theme.inkMuted)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.body.weight(.medium))
                    .foregroundStyle(Theme.inkMuted)
            }
            .padding(.vertical, 14)
            .padding(.leading, 20)
            .padding(.trailing, 18)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.cardCorner))
            .contentShape(RoundedRectangle(cornerRadius: Theme.cardCorner))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("\(article.title), \(Text("\(article.minutes) minutes"))"))
    }
}
