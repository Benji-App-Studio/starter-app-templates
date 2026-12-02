import SwiftUI

/// The title block at the top of a screen: a condensed title, a quiet line under it and an optional
/// trailing control. The four tab screens set `masthead`, the full-size scoreboard face; pushed
/// screens keep the smaller display size so long exercise names can wrap.
struct ScreenHeader<Trailing: View>: View {
    let title: String
    var subtitle: String?
    var masthead = false
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: masthead ? 0 : Theme.Spacing.xxs) {
                Text(title)
                    .font(masthead ? Theme.Typeface.masthead : Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(masthead ? 1 : 2)
                    .minimumScaleFactor(masthead ? Theme.Fit.button : 1)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle)
                        .font(masthead ? Theme.Typeface.label : Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .padding(.top, Theme.Spacing.xs)
    }
}

extension ScreenHeader where Trailing == EmptyView {
    init(title: String, subtitle: String? = nil, masthead: Bool = false) {
        self.init(title: title, subtitle: subtitle, masthead: masthead) { EmptyView() }
    }
}
