import SwiftUI

/// "How are you feeling today?" with "Add symptom". Once something is logged it becomes
/// "My symptoms" with the logged items, a + and "Check report".
struct FeelingCard: View {
    let log: DayLog?
    let onAdd: () -> Void
    let onReport: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var items: [String] {
        guard let log else { return [] }
        let symptoms = log.symptoms.compactMap { CycleConfig.symptom($0.id)?.title }
        let moods = log.moods.map { CycleConfig.title(of: $0, in: CycleConfig.moods) }
        return symptoms + moods
    }

    var body: some View {
        if items.isEmpty {
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("How are you feeling today?")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text("Tell us about your body to get insights.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                    Button("Add symptom", action: onAdd)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.onViolet)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(Theme.violet, in: .capsule)
                        .fixedSize()
                        .buttonStyle(PressStyle())
                        .padding(.top, Theme.Spacing.xxs)
                }
                Spacer(minLength: 0)
                // At the accessibility text sizes the words need the whole width.
                if !typeSize.isAccessibilitySize {
                    Mascot(pose: .think, size: Theme.Size.smallArt + 16)
                }
            }
            .card()
        } else {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("My symptoms")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                FlowLayout {
                    ForEach(items, id: \.self) { item in
                        Text(item)
                            .font(Theme.Typeface.caption.weight(.medium))
                            .foregroundStyle(Theme.accent)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xs)
                            .background(Theme.accentSoft, in: .capsule)
                    }
                    Button(action: onAdd) {
                        Image(systemName: "plus")
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(Theme.accent)
                            .frame(width: 32, height: 32)
                            .background(Theme.accentSoft, in: .circle)
                            .frame(width: Theme.Size.tapTarget, height: 32)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("Edit today's log")
                }
                Button("Check report", action: onReport)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.onViolet)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                    .background(Theme.violet, in: .capsule)
                    .buttonStyle(PressStyle())
            }
            .card()
        }
    }
}
