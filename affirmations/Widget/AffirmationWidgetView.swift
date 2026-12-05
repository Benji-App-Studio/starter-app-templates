import SwiftUI
import WidgetKit

struct AffirmationWidgetView: View {
    let entry: AffirmationEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryInline:
            Text(entry.text)
        case .accessoryRectangular:
            Text(entry.text)
                .font(.system(.footnote, design: .serif, weight: .medium))
                .multilineTextAlignment(.leading)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .containerBackground(for: .widget) { Color.clear }
        default:
            Text(entry.text)
                .font(.system(family == .systemSmall ? .callout : .title3, design: .serif, weight: .medium))
                .foregroundStyle(entry.style.ink)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .containerBackground(for: .widget) { entry.style.gradient }
        }
    }
}
