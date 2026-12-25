import SwiftUI

struct ChallengeRow: View {
    let challenge: Challenge
    let progress: Double
    let currencyCode: String
    let onDelete: () -> Void
    @State private var confirmsDelete = false

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            summary
            IconButton(title: "Delete challenge", systemImage: "trash") { confirmsDelete = true }
        }
        .card()
        .confirmationDialog("Delete \(challenge.name)?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: onDelete)
        } message: {
            Text("The challenge leaves your Progress and your Diary. Trophies you won stay.")
        }
    }

    private var summary: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: challenge.symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Theme.coral)
                .frame(width: Theme.Size.goalIcon, height: Theme.Size.goalIcon)
                .background(Theme.coral.opacity(0.14), in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(challenge.name)
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                ProgressBar(value: progress, tint: Theme.coral)
            }
        }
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
