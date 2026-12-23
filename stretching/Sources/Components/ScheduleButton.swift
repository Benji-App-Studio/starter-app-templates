import SwiftUI

/// The + on a class: opens the schedule sheet.
struct ScheduleButton: View {
    let item: StretchClass
    var tint: Color = Theme.accent
    @State private var isScheduling = false

    var body: some View {
        Button { isScheduling = true } label: {
            Image(systemName: "plus.circle")
                .font(.body.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Schedule \(item.title)")
        .sheet(isPresented: $isScheduling) {
            ScheduleSheet(item: item)
        }
    }
}
