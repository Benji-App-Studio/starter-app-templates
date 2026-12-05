import Foundation

extension Notification.Name {
    /// Posted after any task write so the app rebuilds pending alerts.
    static let tasksChanged = Notification.Name("dayline.tasksChanged")
}
