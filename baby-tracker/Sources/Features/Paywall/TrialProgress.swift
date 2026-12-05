import SwiftUI

/// Seven day dots: the days used are filled, today's is outlined in apricot.
struct TrialProgress: View {
    let daysLeft: Int
    @State private var filled = false

    var body: some View {
        let used = TrialConfig.days - daysLeft
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(0..<TrialConfig.days, id: \.self) { day in
                Capsule()
                    .fill(day < used && filled ? Theme.apricot : Theme.raised)
                    .overlay { Capsule().strokeBorder(day == used ? Theme.apricot : .clear, lineWidth: 2) }
                    .frame(height: 10)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("\(daysLeft) of \(TrialConfig.days) trial days left")
        .onAppear { withAnimation(Motion.fill) { filled = true } }
    }
}
