import SwiftUI

/// The profile: avatar and level, name, how long you've been on your way, and your compass.
struct ProfileView: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @State private var editsName = false
    @State private var draftName = ""
    @State private var editsAffirmation = false
    @State private var draftAffirmation = ""

    var body: some View {
        ScrollView {
            GustStack(alignment: .center, from: 0) {
                SnapshotReader(tick: .seconds(30)) { _, snapshot in
                    VStack(spacing: Theme.Spacing.sm) {
                        AvatarView(style: model.avatar, size: Theme.Size.avatarLarge)
                        Text(model.profile.displayName)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                        Label("Level \(GoalBook.level(in: snapshot, earned: model.seenGoals)) · \(GoalBook.points(in: snapshot, earned: model.seenGoals)) points", systemImage: "bolt.fill")
                            .font(Theme.Typeface.labelStrong)
                            .foregroundStyle(Theme.secondary)
                        AdaptiveStack(spacing: Theme.Spacing.sm) {
                            pill("Edit name", systemImage: "pencil", action: startEditingName)
                            pill("Customize avatar", systemImage: "face.smiling") { router.open(.avatar) }
                        }
                    }
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionTitle(title: "My journey")
                    Label("On my way since \(journeyStart.formatted(date: .long, time: .omitted))", systemImage: "calendar")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .card()
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionTitle(title: "My compass", accessory: "Edit", action: startEditingAffirmation)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        if let reason = model.profile.reason {
                            Label(reason.title, systemImage: reason.symbol)
                                .font(Theme.Typeface.heading)
                                .foregroundStyle(Theme.ink)
                        }
                        Text(model.profile.affirmation.isEmpty ? "Add a sentence to come back to when it's hard." : model.profile.affirmation)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(model.profile.affirmation.isEmpty ? Theme.secondary : Theme.ink)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .card(tint: Theme.mint.opacity(0.14))
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .under(FlowHeader(leading: .close, trailingTitle: "Settings", trailingAction: openSettings, onLeading: router.close))
        .alert("Your name", isPresented: $editsName) {
            TextField("Name", text: $draftName)
            Button("Save", action: saveName)
                .disabled(draftName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            Button("Cancel", role: .cancel) {}
        }
        .alert("My compass", isPresented: $editsAffirmation) {
            TextField("I'm doing this because…", text: $draftAffirmation)
            Button("Save", action: saveAffirmation)
            Button("Cancel", role: .cancel) {}
        }
    }

    private func pill(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.accentInk)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tapTarget)
                .background(Theme.surface.raised, in: .capsule)
        }
        .buttonStyle(PressStyle())
    }

    private func openSettings() {
        router.open(.settings)
    }

    private func startEditingName() {
        draftName = model.profile.name
        editsName = true
    }

    private func saveName() {
        let trimmed = String(draftName.trimmingCharacters(in: .whitespacesAndNewlines).prefix(OnboardingFlow.nameLimit))
        if !trimmed.isEmpty { model.profile.name = trimmed }
    }

    private func startEditingAffirmation() {
        draftAffirmation = model.profile.affirmation
        editsAffirmation = true
    }

    private func saveAffirmation() {
        model.profile.affirmation = String(draftAffirmation.trimmingCharacters(in: .whitespacesAndNewlines).prefix(140))
    }

    /// The quit date when it is before the day the app was installed: someone who quit two weeks
    /// ago has been on their way for two weeks, not since today.
    private var journeyStart: Date {
        min(model.profile.joinedAt, model.profile.quitDate ?? model.profile.joinedAt)
    }
}
