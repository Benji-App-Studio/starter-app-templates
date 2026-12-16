import SwiftUI

/// The sheet behind every drink in the carousel: a big cup in the drink's colour that the person
/// drags to the amount by its white handle, the amount, and "+ WATER". The pale cup on the left goes
/// back to the usual size; the dots on the right open the keypad.
struct AddDrinkSheet: View {
    let beverage: Beverage
    let unit: VolumeUnit
    let hapticsOn: Bool
    let onAdd: (Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var amountMl: Int
    @State private var showsKeypad = false
    @State private var adding = false

    init(beverage: Beverage, unit: VolumeUnit, hapticsOn: Bool, onAdd: @escaping (Int) -> Void) {
        self.beverage = beverage
        self.unit = unit
        self.hapticsOn = hapticsOn
        self.onAdd = onAdd
        _amountMl = State(initialValue: beverage.sizeMl)
    }

    private var capacity: Int { max(beverage.cup.capacityMl(forSize: beverage.sizeMl), amountMl) }
    private var level: Double { Double(amountMl) / Double(capacity) }
    private var tint: Color { Color(light: beverage.hex, dark: beverage.hex) }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            HStack {
                Spacer()
                CloseButton { dismiss() }
            }
            .padding(.horizontal, Theme.Spacing.sm)

            Spacer(minLength: 0)
            cup
            Spacer(minLength: 0)

            HStack(alignment: .firstTextBaseline) {
                Text(Volume.amount(amountMl, in: unit))
                    .font(Theme.Typeface.numeralSheet)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(amountMl)))
                    .animation(Motion.press, value: amountMl)
            }
            .accessibilityHidden(true)

            HStack {
                Button(action: useUsualSize) {
                    CupIcon(style: beverage.cup, color: beverage.hex)
                        .frame(height: Theme.Size.usualCup)
                        .opacity(0.3)
                        .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Usual size, \(Volume.amount(beverage.sizeMl, in: unit))")
                Spacer(minLength: Theme.Spacing.xs)
                PillButton(title: "+ \(beverage.name.uppercased())", tint: tint, foreground: .white, isLoading: adding,
                           height: Theme.Size.pillButtonLarge - Theme.Spacing.xs, font: Theme.Typeface.buttonLarge,
                           tracking: 0.6, action: add)
                Spacer(minLength: Theme.Spacing.xs)
                Button { showsKeypad = true } label: {
                    Image(systemName: "circle.grid.3x3.fill")
                        .font(Theme.Typeface.caption.weight(.heavy))
                        .foregroundStyle(tint.opacity(0.6))
                        .frame(width: Theme.Size.closeButton + Theme.Spacing.xs, height: Theme.Size.closeButton + Theme.Spacing.xs)
                        .background(tint.opacity(0.12), in: .circle)
                        .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Custom amount")
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.md)
        }
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
        .haptic(.selection, trigger: amountMl, enabled: hapticsOn)
        .haptic(.success, trigger: adding, enabled: hapticsOn) { _, new in new }
        .sheet(isPresented: $showsKeypad) {
            CustomAmountSheet(beverage: beverage, unit: unit) { ml in
                amountMl = ml
                add()
            }
            .presentationDetents([.medium])
            .presentationCornerRadius(Theme.Radius.sheet)
        }
    }

    private var cup: some View {
        GeometryReader { geo in
            let height = geo.size.height
            ZStack(alignment: .top) {
                CupLevel(style: beverage.cup, color: beverage.hex, level: level)
                    .animation(reduceMotion ? nil : Motion.press, value: level)
                Image(systemName: "chevron.up.chevron.down")
                    .font(Theme.Typeface.caption.weight(.heavy))
                    .foregroundStyle(tint)
                    .frame(width: Theme.Size.levelHandle, height: Theme.Size.levelHandle)
                    .background(.white, in: .circle)
                    .shadow(color: .black.opacity(0.14), radius: 6, y: 2)
                    .position(x: geo.size.width / 2, y: handleY(height: height))
                    .animation(reduceMotion ? nil : Motion.press, value: level)
            }
            .contentShape(.rect)
            .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                let level = 1 - value.location.y / height
                amountMl = AmountStepper.amount(level: level, capacityMl: beverage.cup.capacityMl(forSize: beverage.sizeMl), unit: unit)
            })
        }
        .frame(width: Theme.Size.sheetCupWidth, height: Theme.Size.sheetCupHeight)
        .accessibilityElement()
        .accessibilityLabel("Amount")
        .accessibilityValue(Volume.amount(amountMl, in: unit))
        .accessibilityAdjustableAction { direction in
            let step = unit == .ml ? 10 : Volume.fromOz(1)
            switch direction {
            case .increment: amountMl = min(capacity, amountMl + step)
            case .decrement: amountMl = max(step, amountMl - step)
            @unknown default: break
            }
        }
    }

    private func handleY(height: CGFloat) -> CGFloat {
        let y = height * (1 - min(1, level))
        return min(height - Theme.Size.levelHandle / 2, max(Theme.Size.levelHandle / 2, y))
    }

    private func useUsualSize() {
        amountMl = beverage.sizeMl
    }

    private func add() {
        guard !adding else { return }
        adding = true
        onAdd(amountMl)
        Task {
            try? await Task.sleep(for: Motion.addLinger)
            dismiss()
        }
    }
}
