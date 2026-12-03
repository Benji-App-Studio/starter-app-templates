import SwiftUI

/// Asked once on Home: set spending limits per category? No / Yes.
struct BudgetPromptCard: View {
    let no: () -> Void
    let yes: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Label("Set category budgets", systemImage: "dollarsign")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Text("Do you want to set spending limits for your expense categories?")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: Theme.Spacing.xs) {
                Button(action: no) {
                    Text("No")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                        .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.field, style: .continuous))
                }
                Button(action: yes) {
                    Text("Yes")
                        .font(Theme.Typeface.body.weight(.semibold))
                        .foregroundStyle(Theme.onAccent)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                        .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.field, style: .continuous))
                }
            }
            .buttonStyle(PressStyle())
        }
        .paperCard()
    }
}
