import SwiftUI

/// The rope is pulled tight, three cloths are pegged on, and a wind goes through them.
struct WelcomePage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date.now

    var body: some View {
        ViewThatFits(in: .vertical) {
            content
            ScrollView { content }.scrollIndicators(.hidden)
        }
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.xl) {
            TimelineView(.animation(paused: reduceMotion)) { timeline in
                WelcomeScene(time: reduceMotion ? 60 : timeline.date.timeIntervalSince(start), still: reduceMotion)
            }
            .frame(minHeight: 260, idealHeight: 330, maxHeight: 480)
            VStack(spacing: Theme.Spacing.sm) {
                Text("Hang up your day")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("One line from the morning to the night. What you plan hangs on it. Where nothing hangs, you are free.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.md)
        .frame(maxWidth: .infinity)
    }
}

/// One picture of the welcome at a moment in time.
private struct WelcomeScene: View {
    let time: Double
    let still: Bool

    private static let words: [(String, TaskColor, CGFloat)] = [
        ("Coffee", .apricot, 84), ("Work", .indigo, 124), ("Walk", .sage, 96),
    ]

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width, height = proxy.size.height
            let tight = ease((time - 0.1) / 0.8)
            let landed = (0..<3).filter { time > drop($0) + 0.3 }.count
            let bounce = (0..<3).reduce(0.0) { sum, index in
                let since = time - drop(index) - 0.3
                return since > 0 ? sum + 9 * exp(-4.5 * since) * sin(since * 13) : sum
            }
            let sag = 90 * (1 - tight) + 9 + CGFloat(landed) * 4 + bounce
            let curve = RopeCurve(from: 9, to: width - 9, y: height * 0.3, sag: sag)
            Canvas { context, _ in
                context.rope(curve.path(), travel: (1 - tight) * 160)
                context.pulley(at: CGPoint(x: 9, y: curve.y), turn: .radians((1 - tight) * 18))
                context.pulley(at: CGPoint(x: width - 9, y: curve.y), turn: .radians((1 - tight) * 18))
            }
            ForEach(0..<3, id: \.self) { index in
                let word = Self.words[index]
                let clothWidth = (width - 60) / 3
                let x = 30 + clothWidth * (CGFloat(index) + 0.5)
                let fall = ease((time - drop(index)) / 0.34)
                let since = time - 2.6 - Double(index) * 0.16
                let gust = still || since < 0 ? 0 : sin(since * 1.9) * (0.35 + 0.35 * abs(sin(since * 0.31)))
                hanging(word, width: clothWidth - 8, wind: gust, pegged: time > drop(index) + 0.3)
                    .rotationEffect(.degrees((1 - fall) * (index == 1 ? -14 : 12)), anchor: .top)
                    .position(x: x, y: curve.height(at: x) + word.2 / 2 - (1 - fall) * 330)
                    .opacity(fall > 0.02 ? 1 : 0)
            }
            let steps = still ? 0 : sin(time * 5)
            Image(decorative: "lumi-wave")
                .resizable()
                .scaledToFit()
                .frame(height: min(height * 0.44, 210))
                .rotationEffect(.degrees(steps * 1.2), anchor: .bottom)
                .position(x: width / 2, y: height - min(height * 0.44, 210) / 2)
        }
        .accessibilityHidden(true)
    }

    private func hanging(_ word: (String, TaskColor, CGFloat), width: CGFloat, wind: CGFloat, pegged: Bool) -> some View {
        Text(word.0)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.ink)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .frame(width: width, height: word.2)
            .background { Cloth(color: word.1, shape: ClothShape(left: 0, middle: 2, wind: wind), hem: 5) }
            .overlay(alignment: .top) {
                HStack { peg; Spacer(); peg }.padding(.horizontal, width * 0.12).offset(y: -6).opacity(pegged ? 1 : 0)
            }
    }

    private var peg: some View {
        Canvas { context, _ in context.peg(at: CGPoint(x: 6, y: 11)) }.frame(width: 12, height: 28)
    }

    private func drop(_ index: Int) -> Double { 0.95 + Double(index) * 0.28 }

    private func ease(_ value: Double) -> CGFloat {
        let t = min(max(value, 0), 1)
        return 1 - pow(1 - t, 3)
    }
}
