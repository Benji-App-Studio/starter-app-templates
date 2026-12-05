import SwiftUI

struct TodayHeader: View {
    @Environment(Profile.self) private var profile
    @Binding var showsSettings: Bool
    let startWorkout: () -> Void
    let logWeight: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button {
                showsSettings = true
            } label: {
                AvatarView(initial: profile.initial, tint: profile.tint.color)
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Profile and settings")
            VStack(alignment: .leading, spacing: 0) {
                Text("Hi, \(profile.displayName)")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: Theme.Spacing.xs)
            Menu {
                Button("Start workout", systemImage: "figure.walk", action: startWorkout)
                Button("Log weight", systemImage: "scalemass", action: logWeight)
            } label: {
                Image(systemName: "plus")
                    .font(.headline)
                    .dynamicTypeSize(...Theme.TypeCap.glyph)
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .background(Theme.accent, in: .circle)
            }
            .accessibilityLabel("Add")
        }
        .padding(.top, Theme.Spacing.xs)
    }
}
