import SwiftUI

/// "My baby is here": the day of birth for a baby that was on the way. The rest of what the family
/// filled in stays.
struct ArrivalSheet: View {
    private let baby: Baby
    @Environment(Navigator.self) private var navigator
    @Environment(\.dismiss) private var dismiss
    @State private var birthDate = Date.now
    @State private var name: String

    init(baby: Baby) {
        self.baby = baby
        _name = State(initialValue: baby.name == BabyFormState.unnamed ? "" : baby.name)
    }

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Welcome, little one", symbol: "xmark", label: "Close", action: { dismiss() }) { EmptyView() }
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    FormGroup {
                        FormField(label: "Your baby's first name", text: $name, isName: true)
                        LogDateRow(label: "Born on", date: $birthDate, components: .date, range: .distantPast...Date.now)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
            }
            .scrollBounceBehavior(.basedOnSize)
            PrimaryButton(title: "Save", isEnabled: !trimmed.isEmpty, action: save)
                .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .presentationDetents([.medium, .large])
    }

    private func save() {
        navigator.birth = Birth(baby: baby, name: trimmed, date: birthDate)
        dismiss()
    }
}
