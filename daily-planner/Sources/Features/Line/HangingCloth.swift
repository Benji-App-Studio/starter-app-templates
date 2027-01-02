import SwiftUI

/// A planned thing on the line: a cloth on two pegs, longer when it takes longer. When it is done the
/// pegs come off, it folds twice, and it stays on the rope as a small bundle.
struct HangingCloth: View {
    let task: PlannerTask
    let day: Date
    let clash: String?
    /// "Before you get up" or "after bedtime", when it hangs outside the day.
    let aside: String?
    let sag: CGFloat
    let wind: Int
    let order: Int
    /// False while it is still in the air on its way to the rope.
    let pegged: Bool
    let onOpen: () -> Void
    let onToggle: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var open: CGFloat = 0
    @State private var bundle: CGFloat = 0

    var body: some View {
        let done = task.isDone(on: day)
        let fold: CGFloat = done ? 2 : 0
        ZStack(alignment: .top) {
            words
                .opacity(done ? 0 : 1)
                .animation(done ? .easeOut(duration: 0.14) : .easeIn(duration: 0.2).delay(reduceMotion ? 0 : 0.72), value: done)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { open = $0 }
                .allowsHitTesting(!done)
                .accessibilityHidden(done)
            folded
                .opacity(done ? 1 : 0)
                .animation(done ? .easeIn(duration: 0.2).delay(reduceMotion ? 0.14 : 0.78) : .easeOut(duration: 0.1), value: done)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { bundle = $0 }
                .allowsHitTesting(done)
                .accessibilityHidden(!done)
        }
        .modifier(FoldHeight(fold: fold, open: open, bundle: bundle))
        .background {
            if open > 0 {
                Color.clear.keyframeAnimator(initialValue: CGFloat.zero, trigger: wind) { [color = task.color, open, bundle, fold, sag] _, wind in
                    FoldingCloth(color: color, open: open, bundle: bundle, fold: fold, sag: sag, wind: wind)
                } keyframes: { _ in
                    let strength: CGFloat = reduceMotion ? 0 : 1
                    LinearKeyframe(0, duration: Double(order % 8) * 0.07 + 0.01)
                    CubicKeyframe(0.9 * strength, duration: 0.45)
                    CubicKeyframe(-0.55 * strength, duration: 0.6)
                    CubicKeyframe(0.3 * strength, duration: 0.6)
                    CubicKeyframe(0, duration: 0.7)
                }
            }
        }
        .overlay { Pegs(sag: sag, lift: done || !pegged ? 1 : 0).animation(.easeOut(duration: 0.28), value: done || !pegged) }
        .animation(reduceMotion ? Motion.still : Motion.fold, value: done)
        .contentShape(.rect)
        .sensoryFeedback(.success, trigger: done) { _, new in new }
        .padding(.bottom, Theme.Spacing.xs)
    }

    private var words: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                                                  : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.xs))
        return layout {
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(alignment: .firstTextBaseline, spacing: 7) {
                        Image(systemName: task.symbol)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(task.color.sign)
                            .accessibilityHidden(true)
                        Text(task.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                    }
                    Text(when)
                        .font(Theme.Typeface.subheadline.monospacedDigit())
                        .foregroundStyle(Theme.ink)
                    if let clash { note("Same time as \(clash)", symbol: "square.on.square") }
                    if let aside { note(aside, symbol: "moon.zzz") }
                    if !task.subtasks.isEmpty {
                        let steps = task.checklist(on: day)
                        note("\(steps.filter(\.isDone).count) of \(steps.count) steps", symbol: "checklist")
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens it")
            Button(action: onToggle) {
                Image(systemName: "circle")
                    .font(.title2)
                    .foregroundStyle(Theme.ink.opacity(0.7))
                    .frame(minWidth: Theme.Size.target, minHeight: Theme.Size.target)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle(scale: 0.85))
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .accessibilityLabel("Done: \(task.title)")
        }
        .padding(.leading, Theme.Spacing.md)
        .padding(.trailing, Theme.Spacing.xs)
        .padding(.top, 26)
        .padding(.bottom, 26)
        .frame(maxWidth: .infinity, minHeight: length, alignment: .top)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var folded: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Button(action: onOpen) {
                Text("\(Text(task.title).fontWeight(.semibold))  \(Text(TimeText.clock(task.startMinute)))")
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.target, alignment: .leading)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            Button(action: onToggle) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(task.color.sign)
                    .frame(minWidth: Theme.Size.target, minHeight: Theme.Size.target)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle(scale: 0.85))
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .accessibilityLabel("Not done: \(task.title)")
        }
        .padding(.leading, Theme.Spacing.md)
        .padding(.trailing, Theme.Spacing.xs)
        .padding(.top, 6)
        .padding(.bottom, 6)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func note(_ text: String, symbol: String) -> some View {
        Label(text, systemImage: symbol)
            .font(Theme.Typeface.caption.weight(.semibold))
            .foregroundStyle(Theme.ink)
    }

    private var length: CGFloat { 92 + CGFloat(min(task.duration, 240)) * 0.4 }

    private var when: String {
        task.duration > 0 ? "\(TimeText.span(task.startMinute, task.endMinute)) · \(DurationText.long(task.duration))"
                          : TimeText.clock(task.startMinute)
    }
}

/// The two pegs. `lift` 1 takes them off the rope.
struct Pegs: View, Animatable {
    var sag: CGFloat
    var lift: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { .init(sag, lift) }
        set { sag = newValue.first; lift = newValue.second }
    }

    var body: some View {
        Canvas { context, size in
            context.opacity = 1 - lift
            for part in [0.14, 0.86] {
                let y = sag * 0.18 + sag * 0.82 * 4 * part * (1 - part)
                context.peg(at: CGPoint(x: size.width * part, y: y + 24), lift: lift * 22)
            }
        }
        // Room above, so that a peg that comes off is not cut.
        .padding(.top, -24)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
