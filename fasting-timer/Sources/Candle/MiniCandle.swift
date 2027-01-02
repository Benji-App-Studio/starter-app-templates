import SwiftUI

/// A small candle for the shelf, the days and the cards. Its flame grows when it is lit.
struct MiniCandle: View {
    let height: CGFloat
    var width: CGFloat = 22
    var isLit = false
    /// Waits before the flame comes, so a row of candles is lit one after another.
    var delay = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var flame = 0.0

    var body: some View {
        VStack(spacing: 0) {
            MiniFlame()
                .frame(width: width * 0.62, height: width * 1.05)
                .scaleEffect(x: flame, y: flame, anchor: .bottom)
                .opacity(min(1, flame * 2))
            Rectangle().fill(Color(hex: 0x5B4030).opacity(0.75)).frame(width: 1.6, height: 4)
            UnevenRoundedRectangle(topLeadingRadius: width * 0.16, bottomLeadingRadius: 3, bottomTrailingRadius: 3, topTrailingRadius: width * 0.16)
                .fill(LinearGradient(colors: [Color(hex: 0xEBA232), Color(hex: 0xFFCF74), Color(hex: 0xF5B240), Color(hex: 0xCF8522)], startPoint: .leading, endPoint: .trailing))
                .overlay(alignment: .top) {
                    Ellipse().fill(Color(hex: 0xFFE1A0)).frame(height: width * 0.22).padding(.horizontal, 1).offset(y: -width * 0.07)
                }
                .frame(width: width, height: max(3, height))
        }
        .task(id: isLit) {
            guard !reduceMotion else { return flame = isLit ? 1 : 0 }
            withAnimation(isLit ? .spring(duration: 0.5, bounce: 0.35).delay(delay) : .easeIn(duration: 0.2)) { flame = isLit ? 1 : 0 }
        }
        .accessibilityHidden(true)
    }
}

private struct MiniFlame: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            Drop().fill(LinearGradient(colors: [Color(hex: 0xFF8A1E), Color(hex: 0xFFC13D)], startPoint: .top, endPoint: .bottom))
            Drop().fill(Color(hex: 0xFFF6D8)).scaleEffect(0.5, anchor: .bottom)
        }
        .shadow(color: Color(hex: 0xFFA63D).opacity(0.7), radius: 5)
    }
}

private struct Drop: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addCurve(to: CGPoint(x: rect.midX, y: rect.minY), control1: CGPoint(x: rect.minX - rect.width * 0.28, y: rect.maxY), control2: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.midY))
        path.addCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control1: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.midY), control2: CGPoint(x: rect.maxX + rect.width * 0.28, y: rect.maxY))
        return path
    }
}
