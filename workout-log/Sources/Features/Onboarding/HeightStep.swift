import SwiftUI

/// "How tall are you?": ft/in · cm toggle, the height in big numbers and a vertical ruler.
struct HeightStep: View {
    @Bindable var flow: OnboardingFlow
    @State private var index = 0

    private static let inchesPerCm = 1 / 2.54
    private static let minInches = 48
    private static let maxInches = 86

    var body: some View {
        QuestionPage(bubble: OnboardingConfig.heightBubble) {
            RackStack(alignment: .center, spacing: Theme.Spacing.md) {
                PillSegment(items: [(false, OnboardingConfig.feetInches), (true, OnboardingConfig.centimetres)],
                            selection: $flow.heightMetric)
                    .frame(maxWidth: Theme.Size.unitToggle)
                HStack(spacing: Theme.Spacing.md) {
                    HeroValue(value: valueText, unit: flow.heightMetric ? OnboardingConfig.centimetres : nil)
                    RulerPicker(axis: .vertical, count: count, majorEvery: flow.heightMetric ? 10 : 12, index: $index)
                        .frame(width: Theme.Size.rulerSelected, height: Theme.Size.rulerTall)
                        .id(flow.heightMetric)
                        .accessibilityLabel(OnboardingConfig.heightBubble)
                        .accessibilityValue(valueText)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .onAppear { index = tick(for: flow.heightCm) }
        .onChange(of: flow.heightMetric) { index = tick(for: flow.heightCm) }
        .onChange(of: index) { _, new in flow.heightCm = centimetres(for: new) }
    }

    private var range: ClosedRange<Int> {
        flow.heightMetric ? OnboardingConfig.heightRangeCm : Self.minInches...Self.maxInches
    }

    private var count: Int { range.count }

    private var valueText: String {
        if flow.heightMetric { return String(Int(flow.heightCm.rounded())) }
        let inches = Int((flow.heightCm * Self.inchesPerCm).rounded())
        return "\(inches / 12)′\(inches % 12)″"
    }

    private func tick(for cm: Double) -> Int {
        let value = flow.heightMetric ? Int(cm.rounded()) : Int((cm * Self.inchesPerCm).rounded())
        return min(max(value, range.lowerBound), range.upperBound) - range.lowerBound
    }

    private func centimetres(for tick: Int) -> Double {
        let value = Double(range.lowerBound + tick)
        return flow.heightMetric ? value : value / Self.inchesPerCm
    }
}
