import SwiftUI

/// Sex, year of birth, weight and height, in the profile's units. Used by onboarding and Settings.
struct BodyFields: View {
    @Environment(Profile.self) private var profile

    private var thisYear: Int { Calendar.current.component(.year, from: .now) }

    var body: some View {
        @Bindable var profile = profile
        VStack(spacing: 0) {
            row("Units") {
                Picker("Units", selection: $profile.units) {
                    ForEach(UnitSystem.allCases) { Text($0.title).tag($0) }
                }
            }
            Divider().overlay(Theme.hairline)
            row("Sex") {
                Picker("Sex", selection: $profile.sex) {
                    ForEach(Sex.allCases) { Text($0.title).tag($0) }
                }
            }
            Divider().overlay(Theme.hairline)
            row("Year of birth") {
                Picker("Year of birth", selection: $profile.birthYear) {
                    ForEach((thisYear - 100...thisYear - 10).reversed(), id: \.self) { Text(String($0)).tag($0) }
                }
            }
            Divider().overlay(Theme.hairline)
            row("Weight") {
                Picker("Weight", selection: $profile.weightInUnits) {
                    ForEach(weightOptions, id: \.self) { Text("\($0) \(profile.units.weightSymbol)").tag($0) }
                }
            }
            Divider().overlay(Theme.hairline)
            row("Height") {
                Picker("Height", selection: $profile.heightInUnits) {
                    ForEach(heightOptions, id: \.self) { Text(heightLabel($0)).tag($0) }
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private func row<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        HStack {
            Text(title)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
            Spacer(minLength: Theme.Spacing.sm)
            content()
                .pickerStyle(.menu)
                .tint(Theme.accent)
                .labelsHidden()
        }
        .frame(minHeight: Theme.Size.fieldRow)
    }

    private var weightOptions: [Int] {
        profile.units == .metric ? Array(30...250) : Array(66...550)
    }

    /// Centimeters, or whole inches in imperial.
    private var heightOptions: [Int] {
        profile.units == .metric ? Array(120...220) : Array(48...86)
    }

    private func heightLabel(_ value: Int) -> String {
        profile.units == .metric ? "\(value) cm" : "\(value / 12)′ \(value % 12)″"
    }
}
