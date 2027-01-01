import SwiftUI
import UIKit

public enum GoatMood: String, CaseIterable, Sendable {
    case calm, suspicious, chewing, kind, quiet, proud

    public var image: UIImage? {
        UIImage(named: "goat-\(rawValue)", in: .module, compatibleWith: nil)
    }
}

/// The goat is decoration, so VoiceOver skips it.
public struct GoatView: View {
    private let mood: GoatMood

    public init(_ mood: GoatMood) {
        self.mood = mood
    }

    public var body: some View {
        Image("goat-\(mood.rawValue)", bundle: .module)
            .resizable()
            .scaledToFit()
            .accessibilityHidden(true)
    }
}

/// The goat in a green circle, used at the top of a screen.
public struct GoatBadge: View {
    private let mood: GoatMood
    private let size: CGFloat

    public init(_ mood: GoatMood, size: CGFloat = 176) {
        self.mood = mood
        self.size = size
    }

    public var body: some View {
        GoatView(mood)
            .frame(width: size * 0.84)
            .padding(.top, size * 0.06)
            .frame(width: size, height: size, alignment: .top)
            .background(Theme.field)
            .clipShape(Circle())
    }
}

/// One slow breath: four seconds in, four seconds out.
struct BreathingGoat: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        PhaseAnimator([false, true]) { breathedIn in
            ZStack {
                Circle()
                    .fill(Theme.fieldSoft.opacity(0.55))
                    .scaleEffect(reduceMotion || breathedIn ? 1 : 0.86)
                    .opacity(reduceMotion && !breathedIn ? 0.4 : 1)
                Circle()
                    .fill(Theme.fieldSoft)
                    .padding(18)
                    .scaleEffect(reduceMotion || breathedIn ? 1 : 0.92)
                GoatView(.calm)
                    .padding(.vertical, 44)
                    .scaleEffect(reduceMotion || breathedIn ? 1 : 0.95)
            }
        } animation: { _ in
            .easeInOut(duration: 4)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
