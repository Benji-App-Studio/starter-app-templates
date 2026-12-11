import Foundation
import SwiftData
import UIKit

/// The two clean-ups Settings offers.
enum DataActions {
    /// Everything the person saved, plus the feed's choices, reminders and the alternate icon.
    /// The first-session moments are not replayed.
    static func deleteAll(context: ModelContext, settings: FeedSettings) {
        try? context.delete(model: CollectionItem.self)
        try? context.delete(model: AffirmationCollection.self)
        try? context.delete(model: Favorite.self)
        try? context.delete(model: OwnAffirmation.self)
        try? context.delete(model: SeenEntry.self)
        try? context.delete(model: PracticeDay.self)
        try? context.delete(model: CustomTheme.self)
        try? context.save()
        Reminders.cancelAll()

        var fresh = FeedState()
        fresh.welcomeSeen = true
        fresh.coachSeen = true
        fresh.reviewAsked = settings.state.reviewAsked
        fresh.shareNudgeSeen = true
        fresh.trialStart = settings.state.trialStart
        fresh.trialSheetSeen = settings.state.trialSheetSeen
        let hadIcon = settings.state.iconName != nil
        settings.state = fresh
        if hadIcon {
            Task { try? await UIApplication.shared.setAlternateIconName(nil) }
        }
    }

    /// Makes the next launch behave like the first: the welcome card, the coach mark, the streak
    /// sheet and the trial sheet come back. Saved affirmations and the feed's choices stay.
    static func resetFirstSession(settings: FeedSettings) {
        settings.state.welcomeSeen = false
        settings.state.coachSeen = false
        settings.state.feedSetUp = false
        settings.state.streakIntroSeen = false
        settings.state.shareNudgeSeen = false
        settings.state.reviewAsked = false
        settings.state.widgetReminder = false
        settings.state.trialStart = nil
        settings.state.trialReminder = false
        settings.state.trialSheetSeen = false
        Reminders.cancelTrialEnding()
    }
}
