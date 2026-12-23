import SwiftUI

/// A colour token. It is a `ShapeStyle` that resolves against the environment's `Palette`, so the
/// accent family follows the look picked in Appearance without any view knowing about it. Tokens
/// with fixed values ignore the palette. Use `color(in:)` where a real `Color` is required
/// (gradient stops, shadows).
nonisolated struct ThemeColor: ShapeStyle, Hashable, Sendable {
    enum Role: Hashable, Sendable {
        case accent, onAccent, accentSoft, clear
        case fixed(light: UInt32, dark: UInt32)
    }

    let role: Role
    var alpha: Double = 1

    init(_ role: Role, alpha: Double = 1) {
        self.role = role
        self.alpha = alpha
    }

    init(light: UInt32, dark: UInt32) {
        role = .fixed(light: light, dark: dark)
    }

    func resolve(in environment: EnvironmentValues) -> Color {
        color(in: environment.palette)
    }

    func color(in palette: Palette) -> Color {
        let base: Color = switch role {
        case .accent: Color(light: palette.accentLight, dark: palette.accentDark)
        case .onAccent: Color(light: 0xFFFFFF, dark: 0x1D120C)
        case .accentSoft: Color(light: palette.softLight, dark: palette.softDark)
        case .clear: .clear
        case let .fixed(light, dark): Color(light: light, dark: dark)
        }
        return alpha == 1 ? base : base.opacity(alpha)
    }

    /// The same token, more transparent. Keeps the type so it can sit in a ternary with a token.
    func opacity(_ value: Double) -> ThemeColor {
        ThemeColor(role, alpha: alpha * value)
    }
}

extension ThemeColor: View {
    /// Lets a token be used wherever a colour view is expected (`.background(Theme.surface)`,
    /// `.listRowBackground(...)`, `Theme.background.ignoresSafeArea()`).
    var body: some View {
        Rectangle().fill(self)
    }
}
