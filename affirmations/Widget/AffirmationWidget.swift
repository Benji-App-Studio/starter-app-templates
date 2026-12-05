import SwiftUI
import WidgetKit

struct AffirmationWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "AffirmationWidget", intent: AffirmationWidgetIntent.self, provider: AffirmationProvider()) { entry in
            AffirmationWidgetView(entry: entry)
        }
        .configurationDisplayName("Affirmation")
        .description("A new line every hour, on your Home Screen or Lock Screen.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular, .accessoryInline])
    }
}
