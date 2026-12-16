import SwiftUI

/// Current or goal weight on two wheels (whole and tenths) with a live card underneath: the BMI
/// band for the current weight, the share to lose for the goal.
struct WeightStep: View {
    let title: String
    let isTarget: Bool
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var whole = 70
    @State private var tenth = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    private var profile: Profile { model.profile }
    private var metric: Bool { profile.usesMetric }
    private var key: String { isTarget ? Profile.Key.target : Profile.Key.weight }
    private var range: ClosedRange<Int> { metric ? 35...250 : 77...550 }

    var body: some View {
        StepScaffold(title: title, placement: .bottom) {
            UnitToggle(metricTitle: "kg", imperialTitle: "lb")
        } content: {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    Picker("Whole", selection: $whole) {
                        ForEach(range, id: \.self) { Text("\($0)").tag($0) }
                    }
                    Picker("Tenths", selection: $tenth) {
                        ForEach(0...9, id: \.self) { Text(".\($0)").tag($0) }
                    }
                    Text(Units.weightUnit(metric: metric))
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.muted)
                        .padding(.trailing, Theme.Spacing.md)
                }
                .pickerStyle(.wheel)
                .frame(height: Theme.Size.pickerWheel)
                .accessibilityElement(children: .contain)
                .accessibilityLabel(isTarget ? "Goal weight" : "Current weight")

                // Shares the free space with the gap under the title, so the wheel sits mid-screen
                // and the card rests just above Continue.
                Spacer(minLength: Theme.Spacing.xl)
                if isTarget { goalCard } else { bmiCard }
            }
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
        .onAppear(perform: load)
        .onChange(of: whole) { save() }
        .onChange(of: tenth) { save() }
        .onChange(of: metric) { load() }
    }

    private var bmiCard: some View {
        let bmi = BodyMath.bmi(weightKg: profile.startWeightKg, heightCm: profile.heightCm)
        let band = BodyMath.bmiBand(bmi)
        return VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            let header = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
                : AnyLayout(HStackLayout())
            header {
                Text("Your BMI: \(bmi.formatted(.number.precision(.fractionLength(1))))")
                    .font(Theme.Typeface.headline)
                if !typeSize.isAccessibilitySize { Spacer() }
                Text(band.title)
                    .font(Theme.Typeface.badge)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(band == .normal ? Theme.successSoft : Theme.apricotSoft, in: .capsule)
            }
            Text(band.note)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
            BMIScale(bmi: bmi)
        }
        .foregroundStyle(Theme.ink)
        .card()
        .contentTransition(.numericText())
        .animation(Motion.value, value: bmi)
    }

    private var goalCard: some View {
        let loss = profile.startWeightKg - profile.targetKg
        let percent = profile.startWeightKg > 0 ? Int((abs(loss) / profile.startWeightKg * 100).rounded()) : 0
        let text = loss > 0
            ? "You'd lose \(percent)% of your weight"
            : loss < 0 ? "You'd gain \(percent)% of your weight" : "You'd keep your current weight"
        return HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(systemName: "target")
                .font(.title3)
                .foregroundStyle(Theme.accent)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(text)
                    .font(Theme.Typeface.headline)
                    .contentTransition(.numericText())
                Text("A steady pace of about 0.5 kg a week is easier to keep up.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
        }
        .foregroundStyle(Theme.ink)
        .card()
        .animation(Motion.value, value: percent)
    }

    private func load() {
        let kilograms = isTarget ? profile.targetKg : profile.startWeightKg
        let display = Units.weightValue(kilograms, metric: metric)
        let rounded = (display * 10).rounded() / 10
        whole = min(max(Int(rounded), range.lowerBound), range.upperBound)
        tenth = Int(((rounded - Double(Int(rounded))) * 10).rounded()) % 10
        if model.answer(key) == nil {
            if isTarget {
                let suggested = (profile.startWeightKg * 0.9 * 10).rounded() / 10
                model.setAnswer(String(suggested), for: key)
                load()
            } else {
                save()
            }
        }
    }

    private func save() {
        let display = Double(whole) + Double(tenth) / 10
        let kilograms = Units.kilograms(fromDisplay: display, metric: metric)
        model.setAnswer(String(format: "%.2f", kilograms), for: key)
    }
}
