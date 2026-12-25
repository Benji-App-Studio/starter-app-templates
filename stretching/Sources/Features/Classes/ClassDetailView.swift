import SwiftUI

/// A class: Noa in its main pose, length, points and difficulty, props, the poses in order, and
/// Start training. Locked classes open the paywall. The player and paywall are presented from here,
/// so the page works the same inside a sheet.
struct ClassDetailView: View {
    let item: StretchClass
    var program: StretchProgram?
    var day: Int?
    @Environment(AppModel.self) private var model
    @State private var launch: ClassLaunch?
    @State private var showsTips = false
    /// Set by the tips sheet; the player opens once the sheet has gone, never on top of it.
    @State private var startsAfterTips = false
    @State private var showsPaywall = false
    @State private var healthNotice: Notice?

    private var isUnlocked: Bool { program.map(model.isUnlocked) ?? model.isUnlocked(item) }

    /// Names the pose the picture shows, which is the class's main pose and not always its first.
    private var heroLabel: String {
        guard let pose = item.poses.first(where: { $0.art == item.art }) else { return "Noa, \(item.title)" }
        return "Noa in \(pose.name)"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                PoseArt(art: item.art, label: heroLabel)
                    .frame(height: Theme.Size.poseStage)
                    .overlay(alignment: .topTrailing) { LockBadge(isLocked: !isUnlocked) }

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    if let program, let day {
                        Text("\(program.title) · Day \(day)")
                            .font(Theme.Typeface.badge)
                            .foregroundStyle(Theme.accent)
                    }
                    Text(item.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(item.subtitle)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .fixedSize(horizontal: false, vertical: true)

                // One row when it fits; otherwise the stats on one line above the buttons;
                // at the largest text sizes each stat on its own line.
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

                Text(item.summary)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionHeader(title: "\(item.steps.count) poses")
                    ForEach(Array(item.steps.enumerated()), id: \.offset) { _, step in
                        if let pose = Catalog.pose(step.poseID) {
                            PoseRow(pose: pose, seconds: model.hold(step.seconds))
                        }
                    }
                }

                if HealthWriter.isAvailable && !model.healthOn {
                    HealthCard { healthNotice = $0 }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .background(Theme.background)
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: isUnlocked ? "Start training" : "Unlock with \(AppConfig.name) Pro") { start() }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.background)
        }
        .sheet(isPresented: $showsTips, onDismiss: {
            guard startsAfterTips else { return }
            startsAfterTips = false
            launch = ClassLaunch(stretchClass: item, programID: program?.id, programDay: day)
        }) {
            ClassTipsSheet {
                startsAfterTips = true
                showsTips = false
            }
        }
        .sheet(isPresented: $showsPaywall) {
            PaywallView { showsPaywall = false }
        }
        .fullScreenCover(item: $launch) { launch in
            PlayerView(launch: launch)
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { showsPaywall = false }
        }
        .noticeAlert($healthNotice)
    }

    private var minutes: Int { item.minutes(at: model.level) }

    @ViewBuilder private var stats: some View {
        stat("\(minutes) min", "clock")
        stat(minutes == 1 ? "1 point" : "\(minutes) points", "star")
        Bolts(level: item.difficulty)
    }

    @ViewBuilder private var actions: some View {
        FavoriteButton(classID: item.id)
        ScheduleButton(item: item)
    }

    private func stat(_ text: String, _ symbol: String) -> some View {
        Label(text, systemImage: symbol)
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(Theme.secondary)
            .labelStyle(.titleAndIcon)
            .lineLimit(1)
            .fixedSize()
    }

    private func start() {
        guard isUnlocked else { return showsPaywall = true }
        if model.showsClassTips {
            showsTips = true
        } else {
            launch = ClassLaunch(stretchClass: item, programID: program?.id, programDay: day)
        }
    }
}
