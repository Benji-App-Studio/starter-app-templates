import SwiftUI

/// Your mat on Home: a stripe for each class you did. Opens Activity.
struct MyMatCard: View {
    let sessions: [ClassSession]
    @Environment(AppModel.self) private var model

    private var line: String {
        let stats = StretchStats(sessions: sessions)
        guard !sessions.isEmpty else { return "Each class weaves one stripe. The first one starts it." }
        let classes = sessions.count == 1 ? "1 class" : "\(sessions.count) classes"
        let minutes = stats.minutes == 1 ? "1 minute" : "\(stats.minutes) minutes"
        return stats.currentStreak > 1 ? "\(classes), \(minutes), \(stats.currentStreak) days in a row" : "\(classes), \(minutes)"
    }

    var body: some View {
        Button { model.tab = .activity } label: {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack {
                    Text("My mat")
                        .font(Theme.Typeface.section)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Theme.muted)
                        .accessibilityHidden(true)
                }
                MyMat(history: MatHistory(sessions: sessions))
                Text(line)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .card()
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens Activity")
    }
}
