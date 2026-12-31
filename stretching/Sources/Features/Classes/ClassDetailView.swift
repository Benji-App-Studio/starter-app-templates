import SwiftUI

/// A class, in Noa's room: she shows its main pose, and the paper below has its length, props, the
/// poses in order, and Start. The class then runs in the same room.
struct ClassDetailView: View {
    let item: StretchClass
    var program: StretchProgram?
    var day: Int?
    @Environment(AppModel.self) private var model
    @Environment(\.now) private var now
    @State private var start = ClassStart()
    @State private var openPose: Int?
    @State private var healthNotice: Notice?

    private var isUnlocked: Bool { program.map(model.isUnlocked) ?? model.isUnlocked(item) }

    var body: some View {
        let hour = RoomHour(at: now)
        RoomPage(art: item.art, hour: hour, start: start) {
            VStack(spacing: Theme.Spacing.xxs) {
                if let program, let day {
                    Text("Day \(day) of \(program.title)")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(hour.secondary)
                }
                Text(item.title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(hour.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(item.subtitle)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(hour.secondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
        } page: {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                facts
                Text(item.summary)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                props
                poses
                if HealthWriter.isAvailable && !model.healthOn {
                    HealthCard { healthNotice = $0 }
                }
            }
        }
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(removing: .title)
        .toolbar(.hidden, for: .tabBar)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !start.isLeaving {
                PrimaryButton(title: isUnlocked ? "Start" : "Unlock with \(AppConfig.name) Pro") {
                    start.start(item, program: program, day: day, model: model)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.background)
                .transition(.move(edge: .bottom))
            }
        }
        .presentsClass(start)
        .noticeAlert($healthNotice)
    }

    // MARK: Facts

    /// One row when it fits; otherwise the facts above the buttons; at the largest text sizes each fact
    /// has its own line.
    private var facts: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.md) {
                stats
                Spacer(minLength: 0)
                actions
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(spacing: Theme.Spacing.md) { stats }
                HStack(spacing: Theme.Spacing.sm) { actions }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                stats
                HStack(spacing: Theme.Spacing.sm) { actions }
            }
        }
    }

    @ViewBuilder private var stats: some View {
        fact("\(item.minutes(at: model.level)) min", "clock")
        fact(item.focus.title, item.focus.symbol)
        Bolts(level: item.difficulty)
    }

    @ViewBuilder private var actions: some View {
        FavoriteButton(classID: item.id)
        ScheduleButton(item: item)
    }

    private func fact(_ text: String, _ symbol: String) -> some View {
        Label(text, systemImage: symbol)
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(Theme.secondary)
            .labelStyle(.titleAndIcon)
            .lineLimit(1)
            .fixedSize()
    }

    private var props: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Label(item.propsLine, systemImage: "shippingbox")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
            ForEach(item.props.filter { $0.substitute != nil }) { prop in
                Text("No \(prop.title.lowercased())? Use \(prop.substitute ?? "") instead.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
    }

    // MARK: Poses

    private var poses: some View {
        let steps = item.steps.compactMap { step in Catalog.pose(step.poseID).map { (pose: $0, seconds: step.seconds) } }
        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "\(steps.count) poses")
            VStack(spacing: 0) {
                ForEach(steps.indices, id: \.self) { index in
                    PoseRow(pose: steps[index].pose, seconds: model.hold(steps[index].seconds), isOpen: openPose == index) {
                        withAnimation(Motion.value) { openPose = openPose == index ? nil : index }
                    }
                    if index < steps.count - 1 {
                        Divider().overlay(Theme.hairline)
                    }
                }
            }
            .card(padding: Theme.Spacing.sm)
        }
        .sensoryFeedback(.selection, trigger: openPose)
    }
}
