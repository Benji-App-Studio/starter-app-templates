import SwiftUI

/// Who made the app. The first line follows the app's name; replace the lines with your own team.
struct CreditsCard: View {
    @Environment(RoomStore.self) private var room
    let onClose: () -> Void

    private static let lines: [(role: String, name: String)] = [
        ("MADE BY", "THE \(AppConfig.name.uppercased()) TEAM"),
        ("ART", "PAINTED FOR \(AppConfig.name.uppercased())"),
        ("TYPE", "GRANDSTANDER, SIL OPEN FONT LICENSE"),
        ("BAKER", StoryConfig.defaultName),
    ]

    var body: some View {
        CardShell(title: "CREDITS") {
            VStack(spacing: Theme.Spacing.md) {
                ForEach(Self.lines, id: \.role) { line in
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(line.role)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.inkSoft)
                        Text(line.name)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.center)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            PetView(skin: room.skin, pose: .wave, size: Theme.Size.pose * 0.5)
            Button("BACK", action: onClose)
                .buttonStyle(.compact(.cream, height: Theme.Size.smallButton))
        }
    }
}
