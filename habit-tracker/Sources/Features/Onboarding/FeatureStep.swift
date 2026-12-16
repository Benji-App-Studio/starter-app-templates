import SwiftUI

/// A feature step: the title and line on top, then a live mockup in a soft phone outline that fades
/// into the wash. The mockup moves every couple of seconds (still with Reduce Motion).
struct FeatureStep: View {
    let slide: FeatureSlide

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tick = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            StepText(title: slide.title, message: slide.message)
            phone
                .frame(maxHeight: .infinity, alignment: .top)
                .accessibilityHidden(true)
        }
        .padding(.top, Theme.Spacing.md)
        .task {
            guard !reduceMotion else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: Motion.mockupInterval)
                withAnimation(Motion.fill) { tick += 1 }
            }
        }
    }

    /// The mockup inside a soft phone outline that fades into the wash, so it reads as a glimpse.
    private var phone: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack {
                Text("9:41").font(Theme.Typeface.micro).foregroundStyle(Theme.ink)
                Spacer()
                Capsule().fill(Theme.ink).frame(width: Theme.Size.phoneIsland, height: Theme.Spacing.lg)
                Spacer()
                Image(systemName: "battery.75percent").font(Theme.Typeface.micro).foregroundStyle(Theme.ink)
            }
            .padding(.horizontal, Theme.Spacing.xs)
            mockup
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: Theme.Size.phoneMock, maxHeight: .infinity)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.phone))
        .padding(Theme.Spacing.xs)
        .background(Theme.surface.opacity(0.6), in: .rect(cornerRadius: Theme.Radius.phone + Theme.Spacing.xs))
        .shadow(color: Theme.shadow, radius: 16, y: 6)
        // The fade masks a padded frame, so the shadow is never cut off in a hard rectangle.
        .padding(Theme.Spacing.xl)
        .mask {
            LinearGradient(stops: [.init(color: .black, location: 0.7), .init(color: .clear, location: 0.97)], startPoint: .top, endPoint: .bottom)
        }
        .padding(-Theme.Spacing.xl)
        .padding(.horizontal, Theme.Spacing.xxl)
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
            ("Meditate", "habit-lotus", .lavender, 10), ("Eat fruit", "habit-apple", .coral, 2), ("Journal", "habit-notebook", .peach, 1),
        ]
        return VStack(spacing: Theme.Spacing.xs) {
            Text("Today").font(Theme.Typeface.captionStrong).foregroundStyle(Theme.ink)
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { day in
                    let share = day == 6 ? Double(tick % 5) / 4 : [1, 0.5, 1, 0.75, 1, 0.25][day]
                    Text("\(12 + day)")
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(day == 6 ? Theme.ink : Theme.muted)
                        .frame(width: Theme.Size.mockDay, height: Theme.Size.mockDay)
                        .background {
                            Circle().stroke(Theme.accentSoft.opacity(0.6), lineWidth: Theme.Line.selection)
                            Circle().trim(from: 0, to: share)
                                .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Line.selection, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                        }
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, Theme.Spacing.xxs)
            ForEach(rows.indices, id: \.self) { index in
                let row = rows[index]
                let value = min(row.3, (tick + index * 2) % (row.3 + 1))
                let share = Double(value) / Double(row.3)
                HStack(spacing: Theme.Spacing.xs) {
                    HabitIconTile(icon: row.1, color: row.2, size: Theme.Size.moodFaceSmall - Theme.Spacing.xxs)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(row.0).font(Theme.Typeface.captionStrong).foregroundStyle(Theme.ink)
                        Text("\(value)/\(row.3)").font(Theme.Typeface.micro).monospacedDigit().foregroundStyle(Theme.secondary)
                    }
                    Spacer()
                    Image(systemName: share >= 1 ? "checkmark" : "plus")
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(share >= 1 ? Theme.onAccent : row.2.solid)
                        .frame(width: Theme.Size.checkBadge, height: Theme.Size.checkBadge)
                        .background(share >= 1 ? row.2.solid : Theme.surface, in: .circle)
                }
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, Theme.Spacing.xs)
                .background {
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            row.2.tint
                            row.2.fill.frame(width: proxy.size.width * share)
                        }
                    }
                }
                .clipShape(.rect(cornerRadius: Theme.Radius.small))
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
            let columns = [7, 14, 21][current]
            let habits: [(String, HabitColor)] = [("habit-apple", .coral), ("habit-book", .butter), ("habit-plant", .mint), ("habit-water", .sky), ("habit-lotus", .lavender)]
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(habits.indices, id: \.self) { row in
                    HStack(spacing: Theme.Spacing.xs) {
                        Image(habits[row].0).resizable().scaledToFit()
                            .frame(width: Theme.Size.flame, height: Theme.Size.flame)
                        HStack(spacing: 2) {
                            ForEach(0..<columns, id: \.self) { cell in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(habits[row].1.solid.opacity((cell * 7 + row * 3 + current) % 4 == 0 ? 0.2 : 0.9))
                                    .aspectRatio(1, contentMode: .fit)
                            }
                        }
                    }
                }
            }
            HStack(spacing: 0) {
                ForEach(Array([("86%", "Met", HabitColor.coral), ("12", "Best day", .sky), ("64", "Done", .mint), ("9", "Streak", .peach)].enumerated()), id: \.offset) { _, stat in
                    VStack(spacing: 2) {
                        Text(stat.0).font(Theme.Typeface.heading).monospacedDigit().foregroundStyle(stat.2.solid)
                        Text(stat.1).font(Theme.Typeface.micro).foregroundStyle(Theme.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, Theme.Spacing.xs)
        }
    }

    private var together: some View {
        let habits: [(String, String, HabitColor, Double, Double)] = [
            ("Read", "habit-book", .butter, 0.45, 0.8), ("Walk", "habit-footprints", .mint, 0.6, 0.7), ("Meditate", "habit-lotus", .lavender, 0.3, 0.9),
        ]
        return VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Group").font(Theme.Typeface.captionStrong).foregroundStyle(Theme.ink).frame(maxWidth: .infinity)
            ForEach(habits.indices, id: \.self) { index in
                let habit = habits[index]
                let now = min(1, habit.3 + Double(tick % 4) * 0.12)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack(spacing: Theme.Spacing.xxs) {
                        Image(habit.1).resizable().scaledToFit().frame(width: Theme.Size.flame, height: Theme.Size.flame)
                        Text(habit.0).font(Theme.Typeface.captionStrong).foregroundStyle(Theme.ink)
                    }
                    racer("dot-cheer", "This week", now, habit.2)
                    racer("dot-proud", "Best week", habit.4, habit.2)
                }
            }
        }
    }

    private func racer(_ face: String, _ label: String, _ value: Double, _ color: HabitColor) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(face).resizable().scaledToFit().frame(width: Theme.Size.moodFaceSmall - Theme.Spacing.xxs, height: Theme.Size.moodFaceSmall - Theme.Spacing.xxs)
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(label).font(Theme.Typeface.micro).foregroundStyle(Theme.secondary)
                    Spacer()
                    Text("\(Int(value * 100))%").font(Theme.Typeface.micro).monospacedDigit().foregroundStyle(Theme.secondary)
                }
                ProgressBar(value: value, color: color.solid)
            }
        }
    }

    private var journey: some View {
        let cards: [(String, String, HabitColor)] = [
            ("Meditate", "habit-lotus", .lavender), ("Eat fruit", "habit-apple", .coral), ("Run", "habit-shoe", .peach), ("Journal", "habit-notebook", .butter),
            ("Drink water", "habit-water", .sky), ("Water plants", "habit-wateringcan", .mint),
        ]
        let done = tick % (cards.count + 1)
        return VStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.sm) {
                ZStack {
                    Circle().stroke(Theme.track, lineWidth: Theme.Spacing.xs - 2)
                    Circle().trim(from: 0, to: Double(done) / Double(cards.count))
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Spacing.xs - 2, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(done)/\(cards.count)").font(Theme.Typeface.captionStrong).monospacedDigit().foregroundStyle(Theme.ink)
                }
                .frame(width: Theme.Size.mockRing, height: Theme.Size.mockRing)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Today's wins").font(Theme.Typeface.captionStrong).foregroundStyle(Theme.ink)
                    Text(done == cards.count ? "All done. Lovely!" : "\(cards.count - done) to go").font(Theme.Typeface.micro).foregroundStyle(Theme.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(.bottom, Theme.Spacing.xs)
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
                            .transition(.opacity)
                    }
                }
                .padding(Theme.Spacing.xs)
                .background(index < done ? card.2.fill : card.2.tint, in: .rect(cornerRadius: Theme.Radius.control))
            }
        }
    }
}
