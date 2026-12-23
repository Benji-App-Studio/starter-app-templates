import SwiftUI

/// Height on a wheel, in centimetres or feet and inches.
struct HeightStep: View {
    let title: String
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var centimeters = 168
    @State private var inches = 66

    private var metric: Bool { model.profile.usesMetric }

    var body: some View {
        StepScaffold(title: title, placement: .center) {
            UnitToggle(metricTitle: "cm", imperialTitle: "ft / in")
        } content: {
            VStack(spacing: Theme.Spacing.lg) {
                Group {
                    if metric {
                        Picker("Height", selection: $centimeters) {
                            ForEach(120...230, id: \.self) { Text("\($0) cm").tag($0) }
                        }
                    } else {
                        Picker("Height", selection: $inches) {
                            ForEach(48...90, id: \.self) { Text("\($0 / 12)′ \($0 % 12)″").tag($0) }
                        }
                    }
                }
                .pickerStyle(.wheel)
                .frame(height: Theme.Size.pickerWheel)
            }
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
        .onAppear {
            let stored = model.profile.heightCm
            centimeters = Int(stored.rounded())
            inches = Int((stored / BodyMath.centimetersPerInch).rounded())
            save(stored)
        }
        .onChange(of: centimeters) { _, value in if metric { save(Double(value)) } }
        .onChange(of: inches) { _, value in if !metric { save(Double(value) * BodyMath.centimetersPerInch) } }
        .onChange(of: metric) {
            let stored = model.profile.heightCm
            centimeters = Int(stored.rounded())
            inches = Int((stored / BodyMath.centimetersPerInch).rounded())
        }
    }

    private func save(_ value: Double) {
        model.setAnswer(String(format: "%.1f", value), for: Profile.Key.height)
    }
}
