import ActivityKit
import SwiftUI
import WidgetKit

/// The running session on the Lock Screen and in the Dynamic Island: the pet, the clock and the bar.
struct FocusLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FocusActivityAttributes.self) { context in
            LockScreenTimer(name: context.attributes.petName, state: context.state, isDone: context.isStale)
                .activityBackgroundTint(Theme.cream)
                .activitySystemActionForegroundColor(Theme.ink)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    PetPicture(state: context.state, isDone: context.isStale, size: 56)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    ActivityClock(state: context.state, isDone: context.isStale)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.honey)
                        .frame(maxWidth: 110, maxHeight: .infinity, alignment: .trailing)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.state.line(name: context.attributes.petName, isDone: context.isStale))
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.onColor)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .frame(maxHeight: .infinity)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ActivityBar(state: context.state, isDone: context.isStale)
                }
            } compactLeading: {
                PetPicture(state: context.state, isDone: context.isStale, size: 26)
            } compactTrailing: {
                ActivityClock(state: context.state, isDone: context.isStale)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.honey)
                    .frame(maxWidth: 52)
            } minimal: {
                PetPicture(state: context.state, isDone: context.isStale, size: 24)
            }
            .keylineTint(Theme.honey)
        }
    }
}
