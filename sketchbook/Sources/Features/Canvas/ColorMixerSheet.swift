import SwiftUI

/// Hue, saturation and brightness for one swatch.
struct ColorMixerSheet: View {
    let initial: UInt32
    let onSave: (UInt32) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var hue: Double = 0
    @State private var saturation: Double = 1
    @State private var brightness: Double = 1

    private var mixed: UIColor {
        UIColor(hue: hue, saturation: saturation, brightness: brightness, alpha: 1)
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: "Mix a colour") { dismiss() }
            HStack(spacing: Theme.Spacing.md) {
                SaturationBrightnessPad(hue: hue, saturation: $saturation, brightness: $brightness)
                    .frame(height: 170)
                VStack(spacing: Theme.Spacing.xs) {
                    swatch(Color(hex: initial), label: "Was")
                    swatch(Color(uiColor: mixed), label: "Now")
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            HueSlider(hue: $hue)
                .frame(height: Theme.Size.tap)
                .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: 0)
            PrimaryButton(title: "Use this colour") {
                onSave(mixed.rgbHex)
                dismiss()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.md)
        }
        .background(Theme.background)
        .onAppear {
            var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            UIColor(rgb: initial).getHue(&h, saturation: &s, brightness: &b, alpha: &a)
            hue = h
            saturation = s
            brightness = b
        }
    }

    private func swatch(_ color: Color, label: String) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .fill(color)
                .frame(width: 64, height: 64)
                .overlay { RoundedRectangle(cornerRadius: Theme.Radius.control).strokeBorder(Theme.hairline) }
            Text(label)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}
