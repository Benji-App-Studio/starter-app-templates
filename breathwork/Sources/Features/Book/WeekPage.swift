import SwiftUI

/// A page of folded card: seven days from left to right, a row for each kind of breath.
struct WeekPage: View {
    let week: BookWeek
    let title: String
    let music: BookMusic
    let open: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(InstrumentStage.self) private var stage
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    /// The hole that is being punched right now.
    @State private var fresh: BookHole?
    @State private var isThrough = false
    @State private var hasFallen = false
    @State private var hits = 0

    private var isPlaying: Bool { music.week == week.id }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .center) {
                Button(action: open) {
                    VStack(alignment: .leading, spacing: 1) {
                        HStack(spacing: 5) {
                            Text(title).font(Theme.Typeface.headline)
                            if !week.holes.isEmpty { Image(systemName: "chevron.right").font(.caption.weight(.bold)) }
                        }
                        Text(week.holes.isEmpty ? "Nothing yet" : "\(Formats.minutes(week.minutes)), \(Formats.count(week.breaths, "breath", "breaths"))")
                            .font(Theme.Typeface.caption)
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tap, alignment: .leading)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle(scale: 0.98))
                .disabled(week.holes.isEmpty)
                .accessibilityHint("Shows the sessions")
                if !week.holes.isEmpty {
                    Button { if isPlaying { music.stop() } else { music.play(week) } } label: {
                        Label(isPlaying ? "Stop" : "Play", systemImage: isPlaying ? "stop.fill" : "play.fill")
                            .font(Theme.Typeface.callout.weight(.bold))
                            .foregroundStyle(Theme.card)
                            .contentTransition(.identity)
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: Theme.Size.tap)
                            .background(Theme.cardInk, in: .capsule)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(isPlaying ? "Stop" : "Play \(title)")
                }
            }
            HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                rowNames
                VStack(spacing: Theme.Spacing.xxs) {
                    days
                    card
                }
            }
            if week.holes.isEmpty {
                Text("Your first breath makes the first hole.")
                    .font(Theme.Typeface.callout)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .foregroundStyle(Theme.cardInk)
        .padding(Theme.Spacing.md)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay { RoundedRectangle(cornerRadius: Theme.Radius.control).strokeBorder(Theme.cardEdge) }
        .sensoryFeedback(.impact(weight: .heavy), trigger: hits)
        .onChange(of: model.justPunched, initial: true) { punch() }
        .onChange(of: model.tab) { punch() }
        .onChange(of: stage.isMoving) { punch() }
    }

    // MARK: The card

    private static let rowHeight: CGFloat = 25

    private var rowNames: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Category.bookRows) { kind in
                // At the largest text the paper stands for the word.
                if typeSize.isAccessibilitySize {
                    PaperSwatch(paper: kind.paper, folds: 2).frame(width: 24, height: 17).frame(height: Self.rowHeight)
                } else {
                    Text(kind.title).font(.caption2.weight(.semibold)).lineLimit(1).frame(height: Self.rowHeight)
                }
            }
        }
        .padding(.top, 20)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityHidden(true)
    }

    private var days: some View {
        HStack(spacing: 0) {
            ForEach(week.days, id: \.self) { day in
                let isToday = Calendar.current.isDateInToday(day)
                Text(day.formatted(.dateTime.weekday(.narrow)))
                    .font(.caption2.weight(isToday ? .heavy : .semibold))
                    .underline(isToday)
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 16)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityHidden(true)
    }

    private var card: some View {
        Canvas { context, size in
            let column = size.width / 7, row = size.height / 6
            for day in 0...7 {
                var fold = Path()
                fold.move(to: CGPoint(x: CGFloat(day) * column, y: 0))
                fold.addLine(to: CGPoint(x: CGFloat(day) * column, y: size.height))
                context.stroke(fold, with: .color(Theme.cardEdge.opacity(0.8)), lineWidth: 1)
            }
            for line in 0..<6 {
                var track = Path()
                let y = (CGFloat(line) + 0.5) * row
                track.move(to: CGPoint(x: 0, y: y))
                track.addLine(to: CGPoint(x: size.width, y: y))
                context.stroke(track, with: .color(Theme.cardEdge.opacity(0.55)), style: StrokeStyle(lineWidth: 1, dash: [1, 4]))
            }
            for hole in week.holes where hole != fresh {
                let slot = Self.slot(hole, in: size)
                context.fill(Path(roundedRect: slot, cornerRadius: slot.height / 2), with: .color(Theme.hole))
            }
        }
        .frame(height: Self.rowHeight * 6)
        .overlay {
            if let fresh {
                GeometryReader { proxy in punching(Self.slot(fresh, in: proxy.size)) }
            }
        }
        .overlay {
            if isPlaying {
                TimelineView(.animation) { timeline in
                    GeometryReader { proxy in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Theme.brassEdge)
                            .overlay { RoundedRectangle(cornerRadius: 1).fill(Theme.brass).padding(1) }
                            .frame(width: 5, height: proxy.size.height + 10)
                            .offset(x: proxy.size.width * music.progress(at: timeline.date) - 2.5, y: -5)
                    }
                }
            }
        }
        .accessibilityElement()
        .accessibilityLabel(spoken)
    }

    private var spoken: String {
        guard !week.holes.isEmpty else { return "An empty page" }
        return Category.bookRows.compactMap { kind in
            let count = Set(week.holes.filter { $0.kind == kind }.map(\.day)).count
            return count == 0 ? nil : "\(kind.title) on \(count) \(count == 1 ? "day" : "days")"
        }
        .joined(separator: ", ")
    }

    private static func slot(_ hole: BookHole, in size: CGSize) -> CGRect {
        let column = size.width / 7, row = size.height / 6
        let line = Category.bookRows.firstIndex(of: hole.kind) ?? 0
        let high = (row - 7) / CGFloat(hole.places) - (hole.places > 1 ? 1.5 : 0)
        return CGRect(x: CGFloat(hole.day) * column + column * 0.08, y: CGFloat(line) * row + 3.5 + CGFloat(hole.place) * (high + 1.5),
                      width: column * hole.width, height: high)
    }

    // MARK: The new hole

    /// The hole goes through the card, and the piece that was in it falls down.
    private func punching(_ slot: CGRect) -> some View {
        ZStack {
            Capsule().fill(Theme.hole).scaleEffect(isThrough ? 1 : 0.01)
            if isThrough {
                Capsule()
                    .fill(Theme.cardEdge)
                    .rotationEffect(.degrees(hasFallen ? 70 : 0))
                    .offset(x: hasFallen ? -9 : 0, y: hasFallen ? 90 : 0)
                    .opacity(hasFallen ? 0 : 1)
            }
        }
        .frame(width: slot.width, height: slot.height)
        .position(x: slot.midX, y: slot.midY)
        .allowsHitTesting(false)
    }

    /// The hole of the session that just ended is made when the page lies open.
    private func punch() {
        guard model.tab == .book, let hole = model.justPunched, week.holes.contains(hole) else { return }
        guard !reduceMotion else { return model.justPunched = nil }
        fresh = hole
        guard !stage.isMoving else { return }
        model.justPunched = nil
        Task {
            try? await Task.sleep(for: .milliseconds(350))
            hits += 1
            BookSounds.punch()
            withAnimation(Motion.quick) { isThrough = true }
            withAnimation(.easeIn(duration: 0.55).delay(0.06)) { hasFallen = true }
            try? await Task.sleep(for: .milliseconds(700))
            fresh = nil
            isThrough = false
            hasFallen = false
        }
    }
}
