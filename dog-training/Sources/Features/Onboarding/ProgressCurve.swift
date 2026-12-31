import SwiftUI

/// "Track the training progress": a rising curve from the commands known now to the whole library.
/// It draws in once; with Reduce Motion it appears complete.
struct ProgressCurve: View {
    let known: Int
    let total: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Track the training progress")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            GeometryReader { proxy in
                let size = proxy.size
                ZStack {
                    curve(in: size)
                        .trim(from: 0, to: drawn)
                        .stroke(Theme.mint, style: StrokeStyle(lineWidth: Theme.Stroke.path, lineCap: .round))
                    Circle().fill(Theme.accent)
                        .frame(width: Theme.Spacing.md, height: Theme.Spacing.md)
                        .position(x: Theme.Spacing.xs, y: size.height - Theme.Spacing.xs)
                    Circle().fill(Theme.mint)
                        .frame(width: Theme.Spacing.md, height: Theme.Spacing.md)
                        .position(x: size.width - Theme.Spacing.xs, y: Theme.Spacing.xs)
                        .scaleEffect(drawn >= 1 ? 1 : 0)
                        .animation(reduceMotion ? nil : Motion.quick.delay(1.95), value: drawn)
                }
            }
            .frame(height: Theme.Size.chart)
            HStack(alignment: .top) {
                label("Now", commands(known), alignment: .leading)
                Spacer()
                label("With \(AppConfig.name)", commands(total), alignment: .trailing)
            }
        }
        .card(padding: Theme.Spacing.lg)
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Progress chart: \(commands(known)) now, \(commands(total)) in \(AppConfig.name)")
        .onAppear {
            if reduceMotion { drawn = 1 } else { withAnimation(Motion.draw.delay(0.55)) { drawn = 1 } }
        }
    }

    private func curve(in size: CGSize) -> Path {
        let inset = Theme.Spacing.xs
        var path = Path()
        path.move(to: CGPoint(x: inset, y: size.height - inset))
        path.addCurve(to: CGPoint(x: size.width - inset, y: inset),
                      control1: CGPoint(x: size.width * 0.55, y: size.height - inset),
                      control2: CGPoint(x: size.width * 0.45, y: inset))
        return path
    }

    private func commands(_ count: Int) -> String {
        count == 1 ? "1 command" : "\(count) commands"
    }

    private func label(_ title: String, _ value: String, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: Theme.Spacing.xxs) {
            Text(title).font(Theme.Typeface.small).foregroundStyle(Theme.muted)
            Text(value).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
        }
    }
}
