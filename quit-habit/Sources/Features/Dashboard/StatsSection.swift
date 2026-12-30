import SwiftData
import SwiftUI

/// "My daily statistics": six check-ins unlock the insights, then the history; plus today's tip.
struct StatsSection: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Query private var checkIns: [CheckIn]
    private let needed = ProgramConfig.statsEntries

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionTitle(title: "My daily statistics")
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text(message)
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(0..<needed, id: \.self) { index in
                        StatsEntryDot(isDone: index < checkIns.count)
                            .frame(maxWidth: .infinity)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(min(checkIns.count, needed)) of \(needed) check-ins")
                if checkIns.count >= needed {
                    Button(action: openHistory) {
                        HStack {
                            Text("See my check-in history")
                                .font(Theme.Typeface.labelStrong)
                                .foregroundStyle(Theme.accentInk)
                            Spacer()
                            if !model.entitled { LockBadge() }
                        }
                        .frame(minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .card()
            Label(Tips.today(), systemImage: "lightbulb")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .card(tint: Theme.lilac.opacity(0.14))
        }
    }

    private var message: String {
        let left = needed - checkIns.count
        if left <= 0 { return "Perfect! Your insights are ready." }
        let count = left == 1 ? "1 more check-in" : "\(left) more check-ins"
        if checkIns.isEmpty { return "\(count) and your insights open." }
        return left <= needed / 2 ? "More than halfway: \(count) and your insights open." : "Good start: \(count) and your insights open."
    }

    private func openHistory() {
        router.open(model.entitled ? .checkInHistory : .paywall)
    }
}
