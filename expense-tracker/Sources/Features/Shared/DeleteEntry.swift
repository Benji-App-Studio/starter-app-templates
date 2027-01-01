import SwiftData
import SwiftUI

extension View {
    /// Asks before an entry goes, and for an entry that repeats, whether the next ones should come.
    func deleteEntryAlert(_ entry: Entry?, isPresented: Binding<Bool>, deleted: @escaping () -> Void = {}) -> some View {
        modifier(DeleteEntryAlert(entry: entry, isPresented: isPresented, deleted: deleted))
    }
}

private struct DeleteEntryAlert: ViewModifier {
    let entry: Entry?
    @Binding var isPresented: Bool
    let deleted: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(AppModel.self) private var model

    private var repeats: Bool { entry.map { $0.repeatRule != .never } ?? false }

    func body(content: Content) -> some View {
        content
            .alert("Delete this entry?", isPresented: $isPresented, presenting: entry) { entry in
                Button(repeats ? "Delete this one" : "Delete", role: .destructive) { remove(entry, stops: false) }
                if repeats {
                    Button("Delete and stop repeating", role: .destructive) { remove(entry, stops: true) }
                }
                Button("Cancel", role: .cancel) {}
            } message: { _ in
                Text(repeats ? "The entries before it stay." : "You cannot get it back.")
            }
            .sensoryFeedback(.warning, trigger: isPresented) { _, new in new && model.haptics }
    }

    private func remove(_ entry: Entry, stops: Bool) {
        withAnimation(Motion.step) { LedgerStore.delete(entry, stopsSeries: stops, in: context) }
        deleted()
    }
}
