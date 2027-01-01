import PauseCore
import SwiftUI

/// Lays items out in rows and wraps to the next row when one is full.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = rows(width: proposal.width ?? .infinity, subviews: subviews)
        let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(0, rows.count - 1))
        return CGSize(width: proposal.width ?? rows.map(\.width).max() ?? 0, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in rows(width: bounds.width, subviews: subviews) {
            var x = bounds.minX
            for (index, size) in row.items {
                subviews[index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private struct Row {
        var items: [(Int, CGSize)] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func rows(width: CGFloat, subviews: Subviews) -> [Row] {
        var rows = [Row()]
        for index in subviews.indices {
            let ideal = subviews[index].sizeThatFits(.unspecified)
            let size = ideal.width > width ? subviews[index].sizeThatFits(ProposedViewSize(width: width, height: nil)) : ideal
            if let last = rows.last, !last.items.isEmpty, last.width + spacing + size.width > width { rows.append(Row()) }
            let row = rows.count - 1
            rows[row].width += size.width + (rows[row].items.isEmpty ? 0 : spacing)
            rows[row].height = max(rows[row].height, size.height)
            rows[row].items.append((index, size))
        }
        return rows
    }
}

/// How much someone wants it, from 1 to 7. VoiceOver sees one control that goes up and down.
public struct WantScale: View {
    @Binding private var value: Int?
    private let earlier: Int?
    private let label: Text
    @Environment(\.dynamicTypeSize) private var textSize

    public init(label: Text, value: Binding<Int?>, earlier: Int? = nil) {
        self.label = label
        _value = value
        self.earlier = earlier
    }

    public var body: some View {
        Group {
            if textSize.isAccessibilitySize {
                FlowLayout { ForEach(1...7, id: \.self) { circle($0).frame(width: 72, height: 72) } }
            } else {
                HStack(spacing: 6) {
                    ForEach(1...7, id: \.self) { circle($0).aspectRatio(1, contentMode: .fit).frame(maxWidth: 48) }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(value.map { Text("\($0) of 7", bundle: .module) } ?? Text("Not answered", bundle: .module))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: value = min(7, (value ?? 0) + 1)
            case .decrement: value = max(1, (value ?? 2) - 1)
            @unknown default: break
            }
        }
    }

    private func circle(_ number: Int) -> some View {
        let isChosen = value == number
        return Button { value = number } label: {
            Text(verbatim: "\(number)")
                .font(.cartnap(.button))
                .minimumScaleFactor(0.5)
                .foregroundStyle(isChosen ? Theme.onInk : Theme.ink)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(isChosen ? Theme.ink : Theme.surface, in: Circle())
                .overlay {
                    if earlier == number, !isChosen {
                        Circle().strokeBorder(Theme.ink, style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
                    }
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityHidden(true)
    }
}

struct TriggerChips: View {
    @Binding var chosen: Set<Trigger>

    var body: some View {
        FlowLayout {
            ForEach(Trigger.allCases, id: \.self) { trigger in
                let isChosen = chosen.contains(trigger)
                Button {
                    if isChosen { chosen.remove(trigger) } else { chosen.insert(trigger) }
                } label: {
                    trigger.label
                        .font(.body.weight(.semibold))
                        .foregroundStyle(isChosen ? Theme.onInk : Theme.ink)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 11)
                        .frame(minHeight: 44)
                        .background(isChosen ? Theme.ink : Theme.surface, in: RoundedRectangle(cornerRadius: 22))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isChosen ? .isSelected : [])
            }
        }
    }
}

private extension Trigger {
    var label: Text {
        switch self {
        case .excited: Text("Excited", bundle: .module)
        case .bored: Text("Bored", bundle: .module)
        case .stressed: Text("Stressed", bundle: .module)
        case .bigSale: Text("Big sale", bundle: .module)
        case .newHobby: Text("New hobby", bundle: .module)
        }
    }
}

/// A text field with its name always visible above it.
struct NamedField: View {
    let name: Text
    @Binding var text: String
    var prefix: String?
    var keyboard: UIKeyboardType = .default
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            name
                .font(.subheadline.weight(.medium))
                .accessibilityHidden(true)
            HStack(spacing: 6) {
                if let prefix { Text(verbatim: prefix).accessibilityHidden(true) }
                TextField(text: $text, prompt: Text(verbatim: "")) { name }
                    .keyboardType(keyboard)
                    .focused($isFocused)
                    .submitLabel(.done)
                    .accessibilityLabel(name)
            }
            .fieldBox(isFocused: isFocused)
            .onTapGesture { isFocused = true }
        }
    }
}

public extension View {
    /// The white box around anything you type in.
    func fieldBox(isFocused: Bool) -> some View {
        padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.fieldCorner))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.fieldCorner)
                    .strokeBorder(isFocused ? Theme.ink : Theme.outline, lineWidth: isFocused ? 2 : 1)
            }
    }
}

/// A held thing: picture, name and price, with room for something at the end.
public struct ItemCard<Trailing: View>: View {
    private let decision: Decision
    private let detail: Text?
    private let photo: Image?
    private let trailing: Trailing
    @Environment(\.dynamicTypeSize) private var textSize

    public init(_ decision: Decision, detail: Text? = nil, photo: Image? = nil, @ViewBuilder trailing: () -> Trailing = { EmptyView() }) {
        self.decision = decision
        self.detail = detail
        self.photo = photo
        self.trailing = trailing()
    }

    public var body: some View {
        let layout = textSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            Thumbnail(photo: photo, symbol: "tag")
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: decision.displayTitle)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(textSize.isAccessibilitySize ? 4 : 2)
                if let detail = detail ?? decision.price.map({ Text(verbatim: $0.formatted) }) {
                    detail
                        .font(.subheadline)
                        .foregroundStyle(Theme.inkMuted)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .padding(12)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.cardCorner))
    }
}

/// The item's photo, or a symbol when there is none.
struct Thumbnail: View {
    let photo: Image?
    let symbol: String

    var body: some View {
        Group {
            if let photo {
                photo.resizable().scaledToFill().accessibilityLabel(Text("Photo", bundle: .module))
            } else {
                Image(systemName: symbol).font(.system(size: 22)).foregroundStyle(Theme.ink).accessibilityHidden(true)
            }
        }
        .frame(width: 52, height: 52)
        .background(Theme.fieldSoft)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

public struct SaveFailedNote: View {
    public init() {}

    public var body: some View {
        Label {
            Text("That didn’t save. Try again.", bundle: .module)
        } icon: {
            Image(systemName: "exclamationmark.circle.fill")
        }
        .font(.body.weight(.semibold))
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 20))
        .onAppear {
            AccessibilityNotification.Announcement(String(localized: "That didn’t save. Try again.", bundle: .module)).post()
        }
    }
}
