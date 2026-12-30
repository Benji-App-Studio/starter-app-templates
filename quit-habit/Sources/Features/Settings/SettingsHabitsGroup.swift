import SwiftUI

/// Old habits: quit date, cigarettes a day, per pack, pack price and currency. These drive every figure.
struct SettingsHabitsGroup: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        @Bindable var model = model
        SettingsGroup(title: "Old habits") {
            SettingsButtonRow(symbol: "calendar", title: "Quit date",
                              value: model.profile.quitDate?.formatted(date: .abbreviated, time: .omitted) ?? "Not set") {
                router.open(.quitDate)
            }
            SettingsRowLayout(symbol: "number", title: "Cigarettes a day") {
                Stepper("\(model.profile.perDay)", value: $model.profile.perDay, in: UserProfile.perDayRange)
                    .font(Theme.Typeface.label)
                    .fixedSize()
            }
            SettingsRowLayout(symbol: "square.stack", title: "Cigarettes per pack") {
                Stepper("\(model.profile.perPack)", value: $model.profile.perPack, in: UserProfile.perPackRange)
                    .font(Theme.Typeface.label)
                    .fixedSize()
            }
            SettingsRowLayout(symbol: "banknote", title: "Pack price") {
                TextField("Price", value: $model.profile.packCost, format: .currency(code: model.profile.currencyCode))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                    .font(Theme.Typeface.label)
                    .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : Theme.Size.priceField)
                    .keyboardDone()
            }
            SettingsRowLayout(symbol: "dollarsign.circle", title: "Currency", showsDivider: false) {
                Picker("Currency", selection: $model.profile.currencyCode) {
                    ForEach(Currency.codes, id: \.self) { Text("\(Currency.symbol(for: $0))  \($0)").tag($0) }
                }
                .labelsHidden()
                .tint(Theme.secondary)
            }
        }
        .onChange(of: model.profile.packCost) { _, cost in
            let clamped = min(max(cost, UserProfile.packCostRange.lowerBound), UserProfile.packCostRange.upperBound)
            if clamped != cost { model.profile.packCost = clamped }
        }
    }
}
