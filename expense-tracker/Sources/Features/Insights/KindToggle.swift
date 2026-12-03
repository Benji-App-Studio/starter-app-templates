import SwiftUI

/// EXPENSES | INCOME as one pill with a sliding rose selection.
struct KindToggle: View {
    @Binding var kind: CategoryKind
    @Namespace private var selection

    var body: some View {
        HStack(spacing: 0) {
            ForEach(CategoryKind.allCases) { option in
                Button {
                    kind = option
                } label: {
                    Text(option == .expense ? "EXPENSES" : "INCOME")
                        .font(Theme.Typeface.caption)
                        .tracking(Theme.tracking)
                        .foregroundStyle(kind == option ? Theme.onAccent : Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background {
                            if kind == option {
                                Capsule().fill(Theme.accent).matchedGeometryEffect(id: "pill", in: selection)
                            }
                        }
                        .contentShape(.capsule)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(kind == option ? .isSelected : [])
            }
        }
        .padding(4)
        .background(Theme.fill, in: .capsule)
        .frame(maxWidth: 280, minHeight: Theme.Size.hit)
        .animation(Motion.quick, value: kind)
    }
}
