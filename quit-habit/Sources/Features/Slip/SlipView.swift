import SwiftData
import SwiftUI

/// Logging a slip: the run is kept in history and a fresh counter starts, but only after a
/// deliberate hold. "Keep counting" leaves everything as it was.
struct SlipView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let attempt: Attempt
    @State private var note = ""
    @State private var didReset = false

    private static let noteLimit = 200

    var body: some View {
        let profile = model.profile
        VStack(spacing: 0) {
            HStack {
                Spacer()
                IconButton(title: "Close", systemImage: "xmark", action: close)
            }
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.top, Theme.Spacing.xs)

            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("A slip, not the end")
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                        Text("Slips happen on the way for a lot of people. Resetting starts a new counter now; the run you just had stays in your history.")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                    }
                    RunSummary(savings: attempt.savings(at: .now), habit: profile.habit.habit, currency: profile.currency)
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("What happened? (optional)")
                            .font(Theme.Typeface.labelStrong)
                            .foregroundStyle(Theme.ink)
                        TextField("A rough day at work, a drink with friends…", text: $note, axis: .vertical)
                            .font(Theme.Typeface.body)
                            .lineLimit(3...6)
                            .padding(Theme.Spacing.md)
                            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                            .overlay {
                                RoundedRectangle(cornerRadius: Theme.Radius.control)
                                    .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
                            }
                            .onChange(of: note) { _, new in
                                if new.count > Self.noteLimit { note = String(new.prefix(Self.noteLimit)) }
                            }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)

            VStack(spacing: Theme.Spacing.xxs) {
                HoldToConfirm(title: "Hold to reset the counter", isBusy: didReset, onConfirm: reset)
                QuietButton(title: "Keep counting", action: close)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.xxs)
        }
        .background(Theme.background)
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Theme.Radius.panel)
        .interactiveDismissDisabled(didReset)
        .sensoryFeedback(.warning, trigger: didReset) { _, new in new }
    }

    private func reset() {
        guard !didReset else { return }
        CounterStore.logSlip(ending: attempt, note: note, profile: model.profile, in: context)
        didReset = true
        dismiss()
    }

    private func close() {
        dismiss()
    }
}
