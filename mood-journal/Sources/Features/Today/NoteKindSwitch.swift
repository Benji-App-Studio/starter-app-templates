import SwiftUI

/// "Grateful for" or "On my mind": two words, the chosen one in ink and underlined.
struct NoteKindSwitch: View {
    @Binding var selection: NoteKind

    var body: some View {
        HStack(spacing: Theme.Spacing.lg) {
            ForEach(NoteKind.allCases) { kind in
                Button {
                    selection = kind
                } label: {
                    Text(kind.title)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(kind == selection ? Theme.ink : Theme.secondary)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(Theme.ink)
                                .frame(height: Theme.Size.hairline * 2)
                                .opacity(kind == selection ? 1 : 0)
                        }
                        .frame(minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(kind == selection ? .isSelected : [])
            }
            Spacer(minLength: 0)
        }
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
