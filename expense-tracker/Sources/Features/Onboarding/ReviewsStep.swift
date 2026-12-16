import SwiftUI

/// "Users ♥ Tallyo": review cards drift slowly upward in a loop. With Reduce Motion they sit still
/// and scroll by hand.
struct ReviewsStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date.now
    @State private var columnHeight: CGFloat = 0

    private let reviews = PaywallConfig.reviews

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                Text("Users")
                Image("Heart")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 34, height: 34)
                    .accessibilityLabel("love")
                Text(AppConfig.name)
            }
            .font(Theme.Typeface.question)
            .foregroundStyle(Theme.ink)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.lg)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            if reduceMotion {
                ScrollView {
                    column
                }
                .scrollIndicators(.hidden)
            } else {
                Color.clear
                    .overlay(alignment: .top) {
                        TimelineView(.animation) { timeline in
                            let travelled = timeline.date.timeIntervalSince(start) * Motion.reviewDrift
                            let offset = columnHeight > 0 ? travelled.truncatingRemainder(dividingBy: columnHeight) : 0
                            VStack(spacing: Theme.Spacing.sm) {
                                column
                                column
                            }
                            .offset(y: -offset)
                        }
                    }
                    .clipped()
                .mask {
                    LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.06),
                                          .init(color: .black, location: 0.8), .init(color: .clear, location: 1)],
                                   startPoint: .top, endPoint: .bottom)
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    private var column: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ForEach(reviews) { ReviewCard(review: $0) }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { columnHeight = $0 + Theme.Spacing.sm }
    }
}
