import AppIntents
import WidgetKit

/// What "Edit Widget" offers: the topic and the color.
struct AffirmationWidgetIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Affirmation"
    static let description = IntentDescription("A new affirmation every hour, from the topic you pick.")

    @Parameter(title: "Topic", default: .general)
    var topic: WidgetTopic

    @Parameter(title: "Color", default: .paper)
    var style: WidgetStyle
}
