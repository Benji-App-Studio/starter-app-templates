import SwiftData
import SwiftUI

/// The instrument with one breath on it: what it is, how long, and Start. You can also pull the bellows
/// open with a finger.
struct BreatheView: View {
    @Environment(AppModel.self) private var model
    @Environment(Profile.self) private var profile
    @Query(sort: \BreathSession.date, order: .reverse) private var sessions: [BreathSession]
    @State private var showsSettings = false
    @State private var showsSound = false
    @State private var place = ScrollPosition(edge: .top)

    var body: some View {
        @Bindable var profile = profile
        let plan = model.plan(for: profile)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                header
                PullToStart(paper: plan.category.paper, title: plan.title, start: start)
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    about(plan)
                    if !plan.isRoutine { LengthPicker(minutes: $profile.dailyMinutes) }
                    HStack(spacing: Theme.Spacing.xs) {
                        PrimaryButton(title: "Start", action: start)
                        Button { showsSound = true } label: {
                            Image(systemName: "slider.horizontal.3")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                                .frame(width: Theme.Size.primaryButton, height: Theme.Size.primaryButton)
                                .background(Theme.sunk, in: .rect(cornerRadius: Theme.Radius.control))
                        }
                        .buttonStyle(PressStyle())
                        .dynamicTypeSize(...Theme.denseTypeLimit)
                        .accessibilityLabel("Sound and light")
                    }
                    words(plan)
                }
                .card()
                FeelingPicker(current: plan.category) { model.pick($0) }
                next(plan)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollPosition($place)
        .scrollIndicators(.hidden)
        .background(Theme.page)
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .onChange(of: model.picked) { withAnimation(Motion.step) { place.scrollTo(edge: .top) } }
        .sheet(isPresented: $showsSettings) { SettingsView() }
        .sheet(isPresented: $showsSound) { SoundSheet() }
    }

    private func start() {
        guard model.playing == nil else { return }
        model.playing = model.plan(for: profile)
    }

    private var header: some View {
        let streak = Stats(sessions: sessions).streak(today: model.today)
        return HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text(AppConfig.name).font(Theme.Typeface.display).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                Text(streak == 0 ? "A few minutes are enough" : "\(Formats.count(streak, "day", "days")) in a row")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: Theme.Spacing.xs)
            Button { showsSettings = true } label: {
                Image(systemName: "gearshape")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .background(Theme.surface, in: .circle)
            }
            .buttonStyle(PressStyle())
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .accessibilityLabel("Settings")
        }
        .padding(.top, Theme.Spacing.xs)
    }

    @ViewBuilder
    private func about(_ plan: SessionPlan) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(plan.title).font(Theme.Typeface.title).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
            Spacer(minLength: Theme.Spacing.xs)
            if plan.isRoutine {
                Text(Formats.minutes(plan.minutes)).font(Theme.Typeface.headline).foregroundStyle(Theme.secondary)
            }
        }
        if plan.isRoutine {
            SetParts(plan: plan)
        } else if let exercise = plan.segments.first?.exercise {
            PatternLabels(exercise: exercise)
        }
    }

    /// Under the button, so that Start is in reach on a small iPhone too.
    private func words(_ plan: SessionPlan) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(plan.summary).font(Theme.Typeface.callout)
            if !plan.isRoutine, let how = plan.segments.first?.exercise.how {
                Text(how).font(Theme.Typeface.caption)
            }
        }
        .foregroundStyle(Theme.secondary)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func next(_ plan: SessionPlan) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Or one of these").font(Theme.Typeface.title3).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                let list = profile.next(after: plan.sourceID)
                ForEach(list) { exercise in
                    ExerciseRow(exercise: exercise) { model.pick(exercise.id) }
                    if exercise != list.last { Divider() }
                }
            }
            .card(padding: Theme.Spacing.sm)
        }
    }
}
