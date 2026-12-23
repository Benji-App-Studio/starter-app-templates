import SwiftData
import SwiftUI

/// A challenge before and while it runs: what it is, what you get, and every day with its state.
/// Accepting shows "You are awesome!"; one challenge runs at a time.
struct ChallengeDetailView: View {
    let challenge: Challenge
    @Environment(\.modelContext) private var context
    @Query(sort: \ChallengeRun.startedAt, order: .reverse) private var runs: [ChallengeRun]
    @State private var confirmsReplace = false
    @State private var confirmsStop = false
    @State private var showsAccepted = false
    @State private var path: ChallengeDayRoute?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(spacing: Theme.Spacing.sm) {
                    ArtImage(challenge.art, height: Theme.Size.heroArt - 40)
                    Text(challenge.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                    Text(challenge.subtitle)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                Text(challenge.summary)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(challenge.highlights, id: \.text) { highlight in
                        Label {
                            Text(highlight.text)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.ink)
                        } icon: {
                            Image(systemName: highlight.symbol)
                                .foregroundStyle(Theme.accent)
                        }
                    }
                }
                .padding(Theme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                SectionHeader(title: "\(challenge.days.count) days")
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(Array(challenge.days.enumerated()), id: \.offset) { offset, day in
                        dayRow(number: offset + 1, day: day)
                    }
                }
            }
            .padding(Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Backdrop())
        .safeAreaInset(edge: .bottom) { bottomAction }
        .navigationTitle(challenge.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if run?.isActive == true {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu("More", systemImage: "ellipsis") {
                        Button("Stop challenge", systemImage: "stop.circle", role: .destructive) { confirmsStop = true }
                    }
                }
            }
        }
        .navigationDestination(item: $path) { route in
            ChallengeDayView(challenge: challenge, day: route.day)
        }
        .confirmationDialog("Start this challenge instead?", isPresented: $confirmsReplace, titleVisibility: .visible) {
            Button("Start \(challenge.title)") { accept() }
        } message: {
            Text("Only one challenge runs at a time. Your current one stops; its finished days stay in your journal.")
        }
        .confirmationDialog("Stop this challenge?", isPresented: $confirmsStop, titleVisibility: .visible) {
            Button("Stop challenge", role: .destructive) { run?.stoppedAt = .now }
        } message: {
            Text("Your entries stay in your journal. You can start it again later.")
        }
        .sheet(isPresented: $showsAccepted) {
            AcceptedView(challenge: challenge) {
                showsAccepted = false
                path = ChallengeDayRoute(challengeID: challenge.id, day: 1)
            }
        }
    }

    /// The latest run of this challenge, active or not.
    private var run: ChallengeRun? {
        runs.first { $0.challengeID == challenge.id && $0.stoppedAt == nil }
    }

    private var otherActive: ChallengeRun? {
        runs.first { $0.isActive && $0.challengeID != challenge.id }
    }

    @ViewBuilder private var bottomAction: some View {
        VStack {
            if let run, run.isActive {
                if let day = run.openDay() {
                    PrimaryButton(title: "Open Day \(day)") {
                        path = ChallengeDayRoute(challengeID: challenge.id, day: day)
                    }
                } else {
                    Label("Day \(run.daysDone + 1) unlocks tomorrow", systemImage: "moon.zzz")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.secondary)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                }
            } else if run?.isFinished == true {
                Label("Challenge completed", systemImage: "checkmark.seal.fill")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.success)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
            } else {
                PrimaryButton(title: "Accept challenge") {
                    if otherActive != nil { confirmsReplace = true } else { accept() }
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.background)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func dayRow(number: Int, day: ChallengeDay) -> some View {
        let state = dayState(number)
        return Button {
            path = ChallengeDayRoute(challengeID: challenge.id, day: number)
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Text("\(number)")
                    .font(Theme.Typeface.headline.monospacedDigit())
                    .foregroundStyle(state == .open ? Theme.onAccent : Theme.ink)
                    .frame(width: 36, height: 36)
                    .background(state == .open ? Theme.accent : (state == .done ? Theme.Pastel.mint : Theme.raised), in: .circle)
                VStack(alignment: .leading, spacing: 2) {
                    Text(day.topic)
                        .font(Theme.Typeface.body.weight(.medium))
                        .foregroundStyle(state == .locked ? Theme.muted : Theme.ink)
                    if state == .open {
                        Text("Ready today")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.accent)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: state.symbol)
                    .foregroundStyle(state == .done ? Theme.success : Theme.muted)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.optionRow)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .disabled(state == .locked)
        .accessibilityValue(state.label)
    }

    private func dayState(_ number: Int) -> DayState {
        guard let run else { return number == 1 ? .preview : .locked }
        if number <= run.daysDone { return .done }
        if number == run.openDay() { return .open }
        return .locked
    }

    private func accept() {
        otherActive?.stoppedAt = .now
        context.insert(ChallengeRun(challengeID: challenge.id))
        showsAccepted = true
    }
}

private enum DayState {
    case done, open, locked, preview

    var symbol: String {
        switch self {
        case .done: "checkmark.circle.fill"
        case .open, .preview: "chevron.right"
        case .locked: "lock"
        }
    }

    var label: String {
        switch self {
        case .done: "Done"
        case .open: "Ready today"
        case .locked: "Locked"
        case .preview: "Preview"
        }
    }
}
