import SwiftUI

/// A feature step: a small live mockup that changes every couple of seconds, then title and line.
struct FeatureStep: View {
    let slide: FeatureSlide

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tick = 0

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                mockup
                    .padding(Theme.Spacing.md)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: Theme.Size.illustration + Theme.Spacing.xxl)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                    .shadow(color: Theme.shadow, radius: 12, y: 4)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .accessibilityHidden(true)
                StepText(title: slide.title, message: slide.message)
            }
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .task {
            guard !reduceMotion else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: Motion.mockupInterval)
                withAnimation(Motion.fill) { tick += 1 }
            }
        }
    }

    @ViewBuilder
    private var mockup: some View {
        switch slide {
        case .record: record
        case .review: review
        case .together: together
        case .journey: journey
        }
    }

    private var record: some View {
        let rows: [(String, String, HabitColor, Int)] = [
            ("Drink water", "habit-water", .sky, 8), ("Read", "habit-book", .butter, 20), ("Walk", "habit-footprints", .mint, 6),
        ]
        return VStack(spacing: Theme.Spacing.sm) {
            ForEach(rows.indices, id: \.self) { index in
                let row = rows[index]
                let value = min(row.3, (tick + index * 2) % (row.3 + 1))
                let met = value >= row.3
                HStack(spacing: Theme.Spacing.sm) {
                    HabitIconTile(icon: row.1, color: row.2, size: Theme.Size.moodFaceSmall)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(row.0).font(Theme.Typeface.label).foregroundStyle(Theme.ink)
                        Text("\(value)/\(row.3)").font(Theme.Typeface.micro).monospacedDigit().foregroundStyle(Theme.secondary)
                    }
                    Spacer()
                    Image(systemName: met ? "checkmark.circle.fill" : "plus.circle.fill")
                        .font(.system(size: Theme.Size.checkBadge))
                        .foregroundStyle(met ? row.2.solid : Theme.surface)
                }
                .padding(Theme.Spacing.sm)
                .background(met ? row.2.fill : row.2.tint, in: .rect(cornerRadius: Theme.Radius.control))
            }
        }
    }

    private var review: some View {
        let labels = ["Weekly", "Monthly", "Yearly"]
        let current = tick % labels.count
        return VStack(spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(labels.indices, id: \.self) { index in
                    Text(labels[index])
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(index == current ? Theme.onAccent : Theme.secondary)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(index == current ? Theme.accent : Theme.sunken, in: .capsule)
                }
            }
            let columns = [7, 14, 26][current]
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 3), count: columns), spacing: 3) {
                ForEach(0..<(columns * 4), id: \.self) { cell in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(HabitColor.allCases[cell / columns % 4].solid.opacity((cell * 7 + current) % 3 == 0 ? 0.2 : 1))
                        .aspectRatio(1, contentMode: .fit)
                }
            }
        }
    }

    private var together: some View {
        let rows: [(String, String, Double)] = [("This week", "dot-cheer", 0.5), ("Last week", "dot-smile", 0.65), ("Best week", "dot-proud", 0.85)]
        return VStack(spacing: Theme.Spacing.md) {
            ForEach(rows.indices, id: \.self) { index in
                let row = rows[index]
                HStack(spacing: Theme.Spacing.sm) {
                    Image(row.1).resizable().scaledToFit().frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(row.0).font(Theme.Typeface.label).foregroundStyle(Theme.ink)
                        ProgressBar(value: index == 0 ? min(1, row.2 + Double(tick % 4) * 0.15) : row.2, color: HabitColor.allCases[index + 2].solid)
                    }
                }
            }
        }
    }

    private var journey: some View {
        let cards: [(String, String, HabitColor)] = [
            ("Meditate", "habit-lotus", .lavender), ("Eat fruit", "habit-apple", .coral), ("Run", "habit-shoe", .peach), ("Journal", "habit-notebook", .butter),
        ]
        let done = tick % (cards.count + 1)
        return VStack(spacing: Theme.Spacing.xs) {
            ForEach(cards.indices, id: \.self) { index in
                let card = cards[index]
                HStack(spacing: Theme.Spacing.sm) {
                    HabitIconTile(icon: card.1, color: card.2, size: Theme.Size.moodFaceSmall)
                    Text(card.0).font(Theme.Typeface.label).foregroundStyle(Theme.ink)
                    Spacer()
                    if index < done {
                        Image(systemName: "checkmark").font(Theme.Typeface.captionStrong).foregroundStyle(Theme.onAccent)
                            .frame(width: Theme.Size.checkBadge, height: Theme.Size.checkBadge)
                            .background(card.2.solid, in: .circle)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding(Theme.Spacing.sm)
                .background(index < done ? card.2.fill : card.2.tint, in: .rect(cornerRadius: Theme.Radius.control))
            }
        }
    }
}
