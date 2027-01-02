import SwiftUI

/// The six papers, each with what it is for. A tap puts the first breath of that kind on the instrument.
struct FeelingPicker: View {
    let current: Category
    let pick: (String) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("What do you need now?").font(Theme.Typeface.title3).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
            let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: typeSize.isAccessibilitySize ? 2 : 3)
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(Category.allCases) { kind in
                    let isOn = kind == current
                    Button {
                        if let first = Catalog.exercises.first(where: { $0.category == kind }) { pick(first.id) }
                    } label: {
                        VStack(spacing: 6) {
                            PaperSwatch(paper: kind.paper)
                                .frame(height: 46)
                            Text(kind.title)
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .padding(6)
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.chip)
                                .strokeBorder(isOn ? Theme.ink : .clear, lineWidth: 2)
                        }
                        .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle(scale: 0.96))
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .card(padding: Theme.Spacing.sm)
            .animation(Motion.quick, value: current)
        }
    }
}
