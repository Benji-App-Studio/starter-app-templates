import SwiftUI

/// The habit curve: slow for the first days, then steadier, with 3, 7 and 30 day markers.
struct PotentialVisual: View {
    private let points: [CGPoint] = [.init(x: 0, y: 0.08), .init(x: 0.2, y: 0.14), .init(x: 0.4, y: 0.32), .init(x: 0.7, y: 0.66), .init(x: 1, y: 0.9)]
    private let markers: [(Double, String)] = [(0.12, "3 days"), (0.4, "7 days"), (0.95, "30 days")]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            DrawOnAppear { amount in
                GeometryReader { proxy in
                    ZStack(alignment: .topLeading) {
                        TrimmedCurve(points: points)
                            .trim(from: 0, to: amount)
                            .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Stroke.chart + 1, lineCap: .round))
                        Text("GOAL")
                            .font(Theme.Typeface.badge)
                            .foregroundStyle(Theme.onApricot)
                            .padding(.horizontal, Theme.Spacing.xs)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(Theme.apricot, in: .capsule)
                            .position(x: proxy.size.width - 28, y: 4)
                            .opacity(amount)
                    }
                }
            }
            .frame(height: Theme.Size.chart)
            HStack {
                ForEach(markers, id: \.1) { marker in
                    Text(marker.1).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                    if marker.1 != markers.last?.1 { Spacer() }
                }
            }
        }
        .card(padding: Theme.Spacing.lg)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Progress starts slowly over the first 3 days, picks up after 7 days and reaches the goal by 30 days.")
    }
}
