import SwiftUI

/// "Stop after" chips: off, 15, 30 or 60 minutes.
struct SleepTimerPicker: View {
    @Environment(SoundPlayer.self) private var player
    @State private var minutes: Int?

    private let options: [Int?] = [nil, 15, 30, 60]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Stop after")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(options, id: \.self) { option in
                    Chip(title: option.map { "\($0) min" } ?? "Off", isSelected: minutes == option, look: .filter) {
                        minutes = option
                        player.setTimer(minutes: option)
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: minutes)
    }
}
