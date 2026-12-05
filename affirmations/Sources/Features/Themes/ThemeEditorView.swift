import SwiftData
import SwiftUI

/// Make your own theme: two colors, a typeface, light or dark words, with a live preview.
struct ThemeEditorView: View {
    /// nil to make a new one.
    let existing: CustomTheme?
    @Environment(FeedSettings.self) private var settings
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var custom: [CustomTheme]
    @State private var top = Color(hex: 0xF3B33D)
    @State private var bottom = Color(hex: 0xC9714F)
    @State private var font = CardFont.serif
    @State private var lightText = true
    @State private var uppercase = false
    @State private var saved = 0

    private var preview: CardTheme {
        CardTheme(id: "preview", name: "", background: .gradient([top.hexValue, bottom.hexValue]), font: font, lightText: lightText, uppercase: uppercase)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    CardBackdrop(theme: preview)
                        .frame(width: 190, height: 280)
                        .overlay {
                            CardText(text: "I am growing at my own pace.", theme: preview, baseSize: 20)
                                .padding(Theme.Spacing.md)
                                .dynamicTypeSize(.large)
                        }
                        .clipShape(.rect(cornerRadius: Theme.Radius.card))
                        .shadow(color: .black.opacity(0.12), radius: 14, y: 6)
                        .animation(Motion.quick, value: preview)
                        .accessibilityLabel("Preview")

                    VStack(spacing: Theme.Spacing.xs) {
                        ColorPicker("Top color", selection: $top, supportsOpacity: false)
                            .editorRow()
                        ColorPicker("Bottom color", selection: $bottom, supportsOpacity: false)
                            .editorRow()
                        Toggle("Light words", isOn: $lightText)
                            .editorRow()
                        Toggle("All capitals", isOn: $uppercase)
                            .editorRow()
                    }
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .tint(Theme.success)

                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Typeface")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        ScrollView(.horizontal) {
                            HStack(spacing: Theme.Spacing.xs) {
                                ForEach(CardFont.allCases) { option in
                                    FilterChip(title: option.title, isSelected: font == option) { font = option }
                                }
                            }
                            .padding(.vertical, Theme.Spacing.xxs)
                        }
                        .scrollIndicators(.hidden)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .background(Theme.background)
            .navigationTitle(existing == nil ? "New theme" : "Edit theme")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Save and use", action: save)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.background)
            }
        }
        .onAppear(perform: load)
        .sensoryFeedback(.selection, trigger: font)
        .sensoryFeedback(.success, trigger: saved)
    }

    private func load() {
        guard let existing else { return }
        top = Color(hex: UInt32(existing.topHex))
        bottom = Color(hex: UInt32(existing.bottomHex))
        font = CardFont(rawValue: existing.fontRaw) ?? .serif
        lightText = existing.lightText
        uppercase = existing.uppercase
    }

    private func save() {
        let theme: CustomTheme
        if let existing {
            theme = existing
            theme.topHex = Int(top.hexValue)
            theme.bottomHex = Int(bottom.hexValue)
            theme.fontRaw = font.rawValue
            theme.lightText = lightText
            theme.uppercase = uppercase
        } else {
            theme = CustomTheme(name: "My theme \(custom.count + 1)", topHex: Int(top.hexValue), bottomHex: Int(bottom.hexValue),
                                fontRaw: font.rawValue, lightText: lightText, uppercase: uppercase)
            context.insert(theme)
        }
        settings.choose(.custom(theme.id.uuidString))
        saved += 1
        dismiss()
    }
}

private extension View {
    func editorRow() -> some View {
        padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.optionRow)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
    }
}

extension Color {
    /// 0xRRGGBB in sRGB, for storing a picked color.
    var hexValue: UInt32 {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        UIColor(self).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        func channel(_ value: CGFloat) -> UInt32 { UInt32((min(max(value, 0), 1) * 255).rounded()) }
        return channel(red) << 16 | channel(green) << 8 | channel(blue)
    }
}
