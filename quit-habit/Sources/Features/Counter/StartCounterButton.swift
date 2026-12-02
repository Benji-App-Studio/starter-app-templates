import SwiftUI

/// "Start my counter": opens the sheet that asks when the person stopped.
struct StartCounterButton: View {
    @State private var showsStart = false

    var body: some View {
        PrimaryButton(title: "Start my counter", systemImage: "timer", action: openStart)
            .sheet(isPresented: $showsStart) {
                StartSheet()
            }
    }

    private func openStart() {
        showsStart = true
    }
}
