import SwiftUI

/// "Customize my diary": intermittent fasting and its plan, and the water goal. The longer fasting
/// plans open the upsell for people without a subscription.
struct DiarySettingsSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var showsUpsell = false
    @State private var waterDraft = 6.0

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    header("Fasting")
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Toggle(isOn: $model.fastingEnabled) {
                            Text("Intermittent fasting")
                                .font(Theme.Typeface.bodyBold)
                                .foregroundStyle(Theme.ink)
                        }
                        .tint(Theme.tick)
                        Text("Follow your fasting plan right on your diary.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                    .padding(Theme.Spacing.md)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.field))
                    if model.fastingEnabled {
                        ForEach(FastingPlan.all) { plan in
                            planRow(plan)
                        }
                    }
                    header("Water challenge")
                    water
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
                .animation(Motion.step, value: model.fastingEnabled)
            }
            .background(Theme.card.ignoresSafeArea())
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

    private func header(_ title: String) -> some View {
        Text(title)
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.muted)
            .padding(.top, Theme.Spacing.lg)
            .padding(.leading, Theme.Spacing.xxs)
            .accessibilityAddTraits(.isHeader)
    }

    private func planRow(_ plan: FastingPlan) -> some View {
        let isOn = model.fastingHours == plan.hours
        let locked = plan.isPremium && !model.entitled
        return Button {
            if locked { showsUpsell = true } else { model.fastingHours = plan.hours }
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(plan.title).font(Theme.Typeface.bodyBold).foregroundStyle(Theme.ink)
                    Text(plan.level).font(Theme.Typeface.footnote).foregroundStyle(Theme.muted)
                }
                Spacer()
                if locked {
                    LockBadge()
                } else if isOn {
                    Image(systemName: "checkmark.circle.fill").font(.title3).foregroundStyle(Theme.tick)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: 60)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.field))
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.field).strokeBorder(isOn ? Theme.tick : .clear, lineWidth: 2))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .transition(.opacity)
    }

    /// The water goal as litres and glasses over a slider, with a one-tap recommended value.
    private var water: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack(alignment: .firstTextBaseline) {
                Text(Measurement(value: Double(model.waterGoal) * 0.25, unit: UnitVolume.liters)
                    .formatted(.measurement(width: .wide, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(0...2)))))
                    .font(Theme.Typeface.number)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text("\(model.waterGoal) glasses")
                    .font(Theme.Typeface.lead)
                    .foregroundStyle(Theme.body)
            }
            .contentTransition(.numericText())
            .animation(Motion.quick, value: model.waterGoal)
            Slider(value: $waterDraft, in: 4...12, step: 1)
                .tint(Theme.button)
                .accessibilityLabel("Water goal")
                .accessibilityValue("\(model.waterGoal) glasses")
            HStack {
                Text("One glass is 250 ml.")
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.muted)
                Spacer()
                Button("Recommended") { waterDraft = 6 }
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .buttonStyle(PillButtonStyle(fill: Theme.card))
                    .disabled(model.waterGoal == 6)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.field))
        .sensoryFeedback(.selection, trigger: model.waterGoal)
        .onAppear { waterDraft = Double(model.waterGoal) }
        .onChange(of: waterDraft) { _, value in model.waterGoal = Int(value) }
    }
}
