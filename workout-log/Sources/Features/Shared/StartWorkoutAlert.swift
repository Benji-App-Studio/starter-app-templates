import SwiftData
import SwiftUI

extension View {
    /// Asks what to do when a workout is started while another is still open.
    func startWorkoutAlert(_ pending: Binding<PendingStart?>) -> some View {
        modifier(StartWorkoutAlert(pending: pending))
    }
}

private struct StartWorkoutAlert: ViewModifier {
    @Binding var pending: PendingStart?
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @State private var isPresented = false

    func body(content: Content) -> some View {
        content
            .onChange(of: pending?.id) { _, new in isPresented = new != nil }
            .alert("A workout is in progress", isPresented: $isPresented, presenting: pending) { start in
                Button("Resume", action: resume)
                Button("Discard and start new", role: .destructive) { replace(start) }
                Button("Cancel", role: .cancel) { pending = nil }
            } message: { start in
                Text(message(for: start))
            }
    }

    private func message(for start: PendingStart) -> String {
        let next = start.routine?.name ?? "an empty workout"
        guard start.activeChecked > 0 else {
            return "\(start.activeName) is still open with nothing checked off. Resume it, or discard it and start \(next)."
        }
        return "\(start.activeName) is still open with \(Formats.count(start.activeChecked, "checked set")). Resume and finish it to save them, or discard them and start \(next)."
    }

    private func resume() {
        pending = nil
        navigator.showsWorkout = true
    }

    private func replace(_ start: PendingStart) {
        pending = nil
        navigator.replaceActive(with: start.routine, in: context)
    }
}
