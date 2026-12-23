import SwiftUI

/// One switch in Edit Activities: a serif name, indented when it belongs under the row above
/// (Bottle Feeding under Breastfeeding), and a hairline that starts where the name starts.
struct EditActivityRow: View {
    let activity: TrackedActivity
    let nested: Bool
    @Binding var isOn: Bool

    var body: some View {
        VStack(spacing: 0) {
            Toggle(isOn: $isOn) {
                Text(activity.title)
                    .font(Theme.Typeface.rowLabel)
                    .foregroundStyle(Theme.ink)
            }
            .tint(Theme.accent)
            .padding(.leading, nested ? 40 : Theme.Spacing.gutter)
            .padding(.trailing, Theme.Spacing.gutter)
            .frame(minHeight: Theme.Size.row)
            CardRule()
                .padding(.leading, nested ? 40 : 0)
        }
    }
}
