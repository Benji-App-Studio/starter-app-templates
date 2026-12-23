import SwiftUI

/// Sex, year of birth, weight and height. Sex opens a menu; the others open an inline wheel under
/// their row, one at a time. Weight and height carry a unit pill that switches the unit system.
/// Used by onboarding (as a card) and Settings (inside a form row).
struct BodyFields: View {
    @Environment(Profile.self) private var profile
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    var isCard = true
    @State private var open: BodyField?

    private var thisYear: Int { Calendar.current.component(.year, from: .now) }

    var body: some View {
        VStack(spacing: 0) {
            sexRow
            divider
            yearSection
            divider
            weightSection
            divider
            heightSection
        }
        .padding(.horizontal, isCard ? Theme.Spacing.md : 0)
        .background {
            if isCard { RoundedRectangle(cornerRadius: Theme.Radius.card).fill(Theme.surface) }
        }
        .clipShape(.rect(cornerRadius: isCard ? Theme.Radius.card : 0))
        .sensoryFeedback(.selection, trigger: open)
        .sensoryFeedback(.selection, trigger: profile.weightTenths)
        .sensoryFeedback(.selection, trigger: profile.birthYear)
        .sensoryFeedback(.selection, trigger: profile.heightInUnits)
    }

    @ViewBuilder private var yearSection: some View {
        @Bindable var profile = profile
        BodyFieldRow(symbol: "birthday.cake", title: "Year of birth", value: String(profile.birthYear),
                     isOpen: open == .birthYear, toggle: { toggle(.birthYear) }) { EmptyView() }
        if open == .birthYear {
            Picker("Year of birth", selection: $profile.birthYear) {
                ForEach(years, id: \.self) { Text(String($0)).tag($0) }
            }
            .wheel()
        }
    }

    @ViewBuilder private var weightSection: some View {
        @Bindable var profile = profile
        BodyFieldRow(symbol: "scalemass", title: "Weight", value: weightLabel, isOpen: open == .weight,
                     toggle: { toggle(.weight) }) {
            UnitPill(metric: "kg", imperial: "lb", units: $profile.units)
        }
        if open == .weight {
            HStack(spacing: 0) {
                Picker("Weight", selection: $profile.weightWhole) {
                    ForEach(Array(profile.weightWholeRange), id: \.self) { Text(String($0)).tag($0) }
                }
                Text(".")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.secondary)
                    .accessibilityHidden(true)
                Picker("Tenths", selection: $profile.weightDecimal) {
                    ForEach(0..<10, id: \.self) { Text(decimalLabel($0)).tag($0) }
                }
            }
            .wheel()
        }
    }

    @ViewBuilder private var heightSection: some View {
        @Bindable var profile = profile
        BodyFieldRow(symbol: "ruler", title: "Height", value: heightLabel(profile.heightInUnits),
                     isOpen: open == .height, toggle: { toggle(.height) }) {
            UnitPill(metric: "cm", imperial: "ft", units: $profile.units)
        }
        if open == .height {
            Picker("Height", selection: $profile.heightInUnits) {
                ForEach(Array(profile.heightRange), id: \.self) { Text(heightLabel($0)).tag($0) }
            }
            .wheel()
        }
    }

    private var years: [Int] { Array((thisYear - 100...thisYear - 10).reversed()) }

    private func decimalLabel(_ tenth: Int) -> String { "\(tenth) \(profile.units.weightSymbol)" }

    private var sexRow: some View {
        @Bindable var profile = profile
        return Menu {
            Picker("Sex", selection: $profile.sex) {
                ForEach(Sex.allCases) { Text($0.title).tag($0) }
            }
        } label: {
            if typeSize.isAccessibilitySize {
                // Same as the other rows at accessibility sizes: no icon, the value under the title.
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text("Sex")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Theme.muted)
                    }
                    Text(profile.sex.title)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, Theme.Spacing.sm)
                .contentShape(.rect)
            } else {
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "figure.stand")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(width: Theme.Size.glyphColumn)
                    Text("Sex")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                    Spacer(minLength: Theme.Spacing.sm)
                    Text(profile.sex.title)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                }
                .frame(minHeight: Theme.Size.fieldRow)
                .contentShape(.rect)
            }
        }
        .accessibilityLabel("Sex, \(profile.sex.title)")
    }

    private var divider: some View {
        Divider()
            .overlay(Theme.hairline)
            .padding(.leading, typeSize.isAccessibilitySize ? 0 : Theme.Size.glyphColumn + Theme.Spacing.sm)
    }

    private var weightLabel: String {
        "\(Formats.weight(profile.weightKg, units: profile.units)) \(profile.units.weightSymbol)"
    }

    private func heightLabel(_ value: Int) -> String {
        profile.units == .metric ? "\(value) cm" : "\(value / 12) ft \(value % 12) in"
    }

    private func toggle(_ field: BodyField) {
        withAnimation(Motion.gated(Motion.step, reduceMotion: reduceMotion)) {
            open = open == field ? nil : field
        }
    }
}

private extension View {
    /// An inline wheel under its row, at the height of a system wheel.
    func wheel() -> some View {
        pickerStyle(.wheel)
            .labelsHidden()
            .frame(height: Theme.Size.wheel)
            .frame(maxWidth: .infinity)
            .transition(.opacity)
    }
}
