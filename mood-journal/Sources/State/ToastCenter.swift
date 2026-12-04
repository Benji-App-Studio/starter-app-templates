import Observation
import SwiftUI

/// The one toast on screen ("Mood added", "Routine updated"). A newer toast replaces an older one.
@Observable
final class ToastCenter {
    private(set) var message: String?
    private var hideTask: Task<Void, Never>?

    func show(_ message: String) {
        hideTask?.cancel()
        self.message = message
        hideTask = Task {
            try? await Task.sleep(for: Motion.toastHold)
            guard !Task.isCancelled else { return }
            self.message = nil
        }
    }
}
