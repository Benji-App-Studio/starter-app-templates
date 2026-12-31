import SwiftData
import SwiftUI

/// The end of a class: the lights come up, Noa cheers, and your stripe is woven into your mat.
struct FinishView: View {
    let session: ClassSession
    let isWholeClass: Bool
    let launch: ClassLaunch
    let health: HealthSave?
    let hour: RoomHour
    /// True while the class leaves the room again.
    let isLeaving: Bool
    let onDone: () -> Void
    @Query(sort: \ClassSession.startedAt) private var sessions: [ClassSession]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var isOpen = false
    /// 0...1, how much of the new stripe is on the mat.
    @State private var stripe = 0.0

    private var isHere: Bool { isOpen && !isLeaving }

    private var history: MatHistory { MatHistory(sessions: sessions, limit: 8) }

    var body: some View {
        VStack(spacing: 0) {
            Image("noa-cheer")
                .resizable()
                .scaledToFit()
                .frame(minHeight: 60, maxHeight: 400)
                .padding(.top, Theme.Spacing.lg)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .opacity(isHere || !reduceMotion ? 1 : 0)
                .offset(x: isHere || reduceMotion ? 0 : isLeaving ? -520 : 520)
                .accessibilityHidden(true)
            panel
                .offset(y: isHere || reduceMotion ? 0 : 640)
                .opacity(isHere || !reduceMotion ? 1 : 0)
        }
        .onAppear(perform: open)
        .sensoryFeedback(.success, trigger: stripe) { _, new in new == 1 }
    }

    private var panel: some View {
        VStack(spacing: Theme.Spacing.md) {
            ViewThatFits(in: .vertical) {
                details
                ScrollView { details }.scrollIndicators(.hidden)
            }
            PrimaryButton(title: "Done", action: onDone)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xl)
        .padding(.bottom, Theme.Spacing.xs)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet)
                .fill(Theme.background)
                .ignoresSafeArea()
        }
        .layoutPriority(1)
    }

    private var details: some View {
        VStack(spacing: Theme.Spacing.md) {
            VStack(spacing: Theme.Spacing.xxs) {
                WrittenText(text: isWholeClass ? "Class complete" : "Well stretched", delay: 0.7)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(session.title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)

            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                MyMat(history: history, height: 84, woven: history.beforeLast + (1 - history.beforeLast) * stripe)
                Text(sessions.count == 1 ? "The first stripe of your mat" : "Your mat has \(sessions.count) stripes now")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                if let line = programLine {
                    Text(line)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .card()

            numbers
            if let health { healthLine(health) }
        }
        .frame(maxWidth: .infinity)
    }

    private var numbers: some View {
        let row = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
        return row {
            tile(session.minutes, session.minutes == 1 ? "minute" : "minutes")
            tile(session.points, session.points == 1 ? "point" : "points", sign: "+")
            if session.calories > 0 {
                tile(session.calories, session.calories == 1 ? "calorie" : "calories")
            }
        }
    }

    private func tile(_ value: Int, _ label: String, sign: String = "") -> some View {
        VStack(spacing: 0) {
            Text("\(sign)\(stripe == 0 && !reduceMotion ? 0 : value)")
                .font(Theme.Typeface.stat)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(value) \(label)")
    }

    private var programLine: String? {
        guard let day = launch.programDay, let program = launch.programID.flatMap(Catalog.program) else { return nil }
        guard session.programDay != nil else {
            return "Day \(day) of \(program.title) stays open, because most of its poses were skipped."
        }
        return day == program.dayCount ? "\(program.title) is done, all \(day) days." : "Day \(day) of \(program.title) is done."
    }

    private func healthLine(_ health: HealthSave) -> some View {
        let text = switch health {
        case .saving: "Saving to Apple Health"
        case .saved: "Saved to Apple Health"
        case .failed: "Not saved to Apple Health. Check its access in the Health app."
        }
        return Label(text, systemImage: health == .failed ? "exclamationmark.circle" : "heart.fill")
            .font(Theme.Typeface.caption.weight(.medium))
            .foregroundStyle(Theme.secondary)
            .contentTransition(.opacity)
            .animation(Motion.quick, value: health)
    }

    private func open() {
        withAnimation(reduceMotion ? Motion.step : Motion.glide) { isOpen = true }
        withAnimation(reduceMotion ? nil : Motion.weave.delay(1.1)) { stripe = 1 }
    }
}
