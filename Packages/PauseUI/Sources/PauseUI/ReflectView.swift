import PauseCore
import SwiftUI

/// Three short questions. The item is already on hold, so every one is optional.
struct ReflectView: View {
    @Bindable var flow: CaptureFlow
    let photo: Image?
    let isAddingPhoto: Bool
    let photoSources: [PhotoSource]
    let onAddPhoto: (PhotoSource) -> Void

    @State private var isEditing: Bool
    @State private var priceText: String
    @FocusState private var isAnswering: Bool
    @Environment(\.dynamicTypeSize) private var textSize

    init(flow: CaptureFlow, photo: Image?, isAddingPhoto: Bool, photoSources: [PhotoSource], onAddPhoto: @escaping (PhotoSource) -> Void) {
        self.flow = flow
        self.photo = photo
        self.isAddingPhoto = isAddingPhoto
        self.photoSources = photoSources
        self.onAddPhoto = onAddPhoto
        let price = flow.decision.price
        _isEditing = State(initialValue: flow.decision.title.isEmpty && price == nil)
        _priceText = State(initialValue: Self.editable(price))
    }

    /// Without commas, which would end up in the wrong place as digits are added or removed.
    private static func editable(_ price: Money?) -> String {
        price?.formatted.filter { !"₹,".contains($0) } ?? ""
    }

    var body: some View {
        FillingScreen(background: Theme.page) {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 12) {
                    item
                    if isAddingPhoto {
                        addingPhoto
                    } else if !photoSources.isEmpty, isEditing || photo == nil {
                        photoMenu
                    }
                }
                question(Text("What do you own that already does this?", bundle: .module)) {
                    TextField(text: $flow.decision.alreadyOwn, prompt: Text(verbatim: ""), axis: .vertical) {
                        Text("What do you own that already does this?", bundle: .module)
                    }
                    .accessibilityLabel(Text("What do you own that already does this?", bundle: .module))
                    .lineLimit(1...4)
                    .focused($isAnswering)
                    .fieldBox(isFocused: isAnswering)
                }
                question(Text("How much do you want it?", bundle: .module)) {
                    VStack(spacing: 8) {
                        WantScale(label: Text("How much do you want it?", bundle: .module), value: $flow.decision.wantBefore)
                        HStack {
                            Text("Barely", bundle: .module)
                            Spacer()
                            Text("Badly", bundle: .module)
                        }
                        .font(.footnote)
                        .foregroundStyle(Theme.inkMuted)
                        .accessibilityHidden(true)
                    }
                }
                question(Text("What’s behind it?", bundle: .module)) {
                    TriggerChips(chosen: $flow.decision.triggers)
                }
                if textSize.isAccessibilitySize { finish }
            }
            .keepsFullHeight()
            .font(.body)
            .foregroundStyle(Theme.ink)
        } pinned: {
            if !textSize.isAccessibilitySize { finish.padding(.vertical, 8) }
        }
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: priceText) { flow.decision.price = PriceParser.typed(priceText) }
        // A shared item's price can arrive while the questions are open.
        .onChange(of: flow.decision.price) { _, price in
            if price != PriceParser.typed(priceText) { priceText = Self.editable(price) }
        }
    }

    @ViewBuilder private var item: some View {
        if isEditing {
            VStack(alignment: .leading, spacing: 12) {
                NamedField(name: Text("What is it?", bundle: .module), text: $flow.decision.title)
                NamedField(name: Text("Price", bundle: .module), text: $priceText, prefix: "₹", keyboard: .decimalPad)
                if flow.decision.price == nil, !priceText.trimmingCharacters(in: .whitespaces).isEmpty {
                    Text("I can’t read that price", bundle: .module)
                        .font(.subheadline)
                        .foregroundStyle(Theme.inkMuted)
                }
            }
        } else {
            Button { isEditing = true } label: {
                ItemCard(flow.decision, photo: photo) {
                    Image(systemName: "pencil").foregroundStyle(Theme.inkMuted).padding(.trailing, 4)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(verbatim: [flow.decision.displayTitle, flow.decision.price?.formatted].compactMap(\.self).joined(separator: ", ")))
            .accessibilityHint(Text("Changes the name or price", bundle: .module))
        }
    }

    private var addingPhoto: some View {
        HStack(spacing: 12) {
            ProgressView()
                .frame(width: 52, height: 52)
                .background(Theme.fieldSoft, in: RoundedRectangle(cornerRadius: 14))
                .accessibilityHidden(true)
            Text("Adding your photo", bundle: .module).font(.body.weight(.semibold))
        }
    }

    private var photoMenu: some View {
        Menu {
            if photoSources.contains(.camera) {
                Button { onAddPhoto(.camera) } label: { Label(title: { Text("Take a photo", bundle: .module) }, icon: { Image(systemName: "camera") }) }
            }
            if photoSources.contains(.library) {
                Button { onAddPhoto(.library) } label: { Label(title: { Text("Choose a photo", bundle: .module) }, icon: { Image(systemName: "photo") }) }
            }
        } label: {
            HStack(spacing: 12) {
                Thumbnail(photo: photo, symbol: "camera").accessibilityHidden(true)
                (photo == nil ? Text("Add a photo", bundle: .module) : Text("Change photo", bundle: .module))
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func question(_ title: Text, @ViewBuilder answer: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            title
                .cartnapText(.heading)
                .accessibilityAddTraits(.isHeader)
            answer()
        }
    }

    private var finish: some View {
        VStack(spacing: 8) {
            if flow.saveFailed { SaveFailedNote() }
            PrimaryButton(finishTitle) { Task { await flow.finishReflecting() } }
            if flow.plannedWait != .none {
                Text("You decide on \(flow.plannedEnd.dayAndTime(from: flow.decision.createdAt))", bundle: .module)
                    .font(.footnote)
                    .foregroundStyle(Theme.inkMuted)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var finishTitle: Text {
        switch flow.plannedWait {
        case .none: Text("Decide now", bundle: .module)
        case .hours(let hours) where hours >= 7 * 24: Text("Hold for \(hours / 24) days", bundle: .module)
        case .hours(let hours): Text("Hold for \(hours) hours", bundle: .module)
        case .untilMorning: Text("Hold until \(flow.plannedEnd.formatted(date: .omitted, time: .shortened))", bundle: .module)
        }
    }
}

extension Date {
    /// "Monday at 9:41 am", or with the date when that weekday could mean two days.
    func dayAndTime(from start: Date) -> String {
        let isThisWeek = timeIntervalSince(start) < 6 * 24 * 3_600
        let day = isThisWeek ? formatted(.dateTime.weekday(.wide)) : formatted(.dateTime.weekday(.wide).day().month(.wide))
        let time = formatted(date: .omitted, time: .shortened)
        return String(localized: "\(day) at \(time)", bundle: .module)
    }
}
