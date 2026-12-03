import SwiftUI

/// "Customize my diary": intermittent fasting and its plan, and the water goal. The longer fasting
/// plans open the upsell for people without a subscription.
struct DiarySettingsSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var showsUpsell = false

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Section {
                    Toggle("Intermittent fasting", isOn: $model.fastingEnabled)
                        .tint(Theme.tick)
                    if model.fastingEnabled {
                        ForEach(FastingPlan.all) { plan in
                            Button {
                                if plan.isPremium && !model.entitled { showsUpsell = true } else { model.fastingHours = plan.hours }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(plan.title).font(Theme.Typeface.bodyBold).foregroundStyle(Theme.ink)
                                        Text(plan.level).font(Theme.Typeface.footnote).foregroundStyle(Theme.muted)
                                    }
                                    Spacer()
                                    if plan.isPremium && !model.entitled {
                                        LockBadge()
                                    } else if model.fastingHours == plan.hours {
                                        Image(systemName: "checkmark").foregroundStyle(Theme.tick)
                                    }
                                }
                                .contentShape(.rect)
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(model.fastingHours == plan.hours ? .isSelected : [])
                        }
                    }
                } header: {
                    Text("Fasting")
                }
                Section {
                    Stepper("Water goal: \(model.waterGoal) glasses", value: $model.waterGoal, in: 4...12)
                    Button("Recommended (6 glasses, 1.5 L)") { model.waterGoal = 6 }
                } header: {
                    Text("Water challenge")
                } footer: {
                    Text("One glass is 250 ml.")
                }
            }
            .navigationTitle("Customize my diary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showsUpsell) { UpsellSheet() }
        }
    }
}
