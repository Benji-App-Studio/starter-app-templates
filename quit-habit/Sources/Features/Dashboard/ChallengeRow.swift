import SwiftUI

/// One challenge with its progress. A tap opens it to change; the trash asks first.
struct ChallengeRow: View {
    let challenge: Challenge
    let progress: Double
    let currencyCode: String
    let onEdit: () -> Void
    let onDelete: () -> Void
    @State private var confirmsDelete = false

    private var isReached: Bool { progress >= 1 }

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Button(action: onEdit) { summary }
                .buttonStyle(PressStyle())
                .accessibilityHint("Change this challenge")
            IconButton(title: "Delete challenge", systemImage: "trash") { confirmsDelete = true }
                .confirmationDialog("Delete \(challenge.name)?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                    Button("Delete", role: .destructive, action: onDelete)
                } message: {
                    Text("The challenge leaves your Progress and your Diary. Trophies you won stay.")
                }
        }
        .card()
    }

    private var summary: some View {
        HStack(spacing: Theme.Spacing.sm) {
            IconWell(symbol: isReached ? "checkmark" : challenge.symbol, tint: isReached ? Theme.mint : Theme.coral, isSolid: isReached)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(challenge.name)
                        .font(Theme.Typeface.labelStrong)
                        .foregroundStyle(Theme.ink)
                    Text(isReached ? "Reached. Enjoy it, you earned it!" : detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(isReached ? Theme.mintInk : Theme.secondary)
                }
                .multilineTextAlignment(.leading)
                ProgressBar(value: progress, tint: isReached ? Theme.mint : Theme.coral)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityValue("\(Int(progress * 100)) percent")
    }

    private var detail: String {
        switch challenge.kindValue {
        case .budget:
            "Saving \(Currency.format(challenge.budget ?? 0, code: currencyCode))"
        case .date:
            "Until \((challenge.targetDate ?? .now).formatted(date: .abbreviated, time: .omitted))"
        }
    }
}
