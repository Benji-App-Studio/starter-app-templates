import SwiftUI

extension EnvironmentValues {
    /// True inside log sheets: form groups run edge to edge like a paper ledger instead of sitting inset.
    @Entry var formBleeds = false
}

/// A white block of form rows separated by hairlines, the shape every log sheet and form uses.
/// Inset with soft corners by default; edge to edge with full-width hairlines inside a log sheet.
struct FormGroup<Content: View>: View {
    @ViewBuilder let content: Content
    @Environment(\.formBleeds) private var bleeds

    var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content) { subviews in
                ForEach(Array(subviews.enumerated()), id: \.offset) { index, subview in
                    if index > 0 {
                        Rectangle()
                            .fill(Theme.hairline)
                            .frame(height: 1)
                            .padding(.leading, bleeds ? 0 : Theme.Spacing.md)
                    }
                    subview
                }
            }
        }
        .background(Theme.surface, in: .rect(cornerRadius: bleeds ? 0 : Theme.Radius.field))
        .overlay(alignment: .top) {
            if bleeds { Rectangle().fill(Theme.hairline).frame(height: 1) }
        }
        .overlay(alignment: .bottom) {
            if bleeds { Rectangle().fill(Theme.hairline).frame(height: 1) }
        }
        .padding(.horizontal, bleeds ? -Theme.Spacing.gutter : 0)
    }
}
