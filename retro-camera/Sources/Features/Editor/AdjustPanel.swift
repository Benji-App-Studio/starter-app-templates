import SwiftUI

/// Pick one adjustment from the row of chips, then set it with the slider. A dot marks the ones in use.
struct AdjustPanel: View {
    @Binding var adjust: Adjustments
    @State private var kind = AdjustKind.exposure

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(AdjustKind.allCases) { item in
                        Button { kind = item } label: {
                            VStack(spacing: Theme.Spacing.xxs) {
                                Image(systemName: item.symbol)
                                    .font(.body)
                                    .frame(width: Theme.Size.tap, height: 36)
                                    .background(
                                        item == kind ? Theme.Darkroom.control : .clear,
                                        in: .rect(cornerRadius: Theme.Radius.chip)
                                    )
                                Text(item.title)
                                    .font(Theme.Typeface.label)
                                    .lineLimit(1)
                            }
                            .foregroundStyle(item == kind ? Theme.Darkroom.ink : Theme.Darkroom.secondary)
                            .frame(minWidth: 60)
                            .overlay(alignment: .topTrailing) {
                                if adjust[keyPath: item.keyPath] != 0 {
                                    Circle().fill(Theme.Darkroom.accent).frame(width: 6, height: 6)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(item == kind ? .isSelected : [])
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
            }
            .scrollIndicators(.hidden)
            .sensoryFeedback(.selection, trigger: kind)

            HStack(spacing: Theme.Spacing.xs) {
                DarkroomSlider(title: kind.title, value: $adjust[dynamicMember: kind.keyPath], range: kind.range)
                Button("Reset", systemImage: "arrow.uturn.backward") {
                    adjust[keyPath: kind.keyPath] = 0
                }
                .labelStyle(.iconOnly)
                .foregroundStyle(Theme.Darkroom.secondary)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .disabled(adjust[keyPath: kind.keyPath] == 0)
            }
            .padding(.horizontal, Theme.Spacing.md)
        }
        .padding(.top, Theme.Spacing.sm)
    }
}
