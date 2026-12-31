import SwiftUI

/// One of the family: face, name, and the age or role.
struct FamilyRow: View {
    let profile: Profile
    let name: String
    let detail: String

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Avatar(profile: profile, size: Theme.Size.badge)
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(Theme.Typeface.rowLabel)
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: Theme.Spacing.xs)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
