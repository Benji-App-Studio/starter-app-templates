import SwiftUI

/// Hours and minutes as two wheels side by side, in 15 minute steps, kept inside `range`.
struct DurationWheel: View {
    @Binding var minutes: Int
    var range: ClosedRange<Int> = 0...(12 * 60 + 45)
    var label = "Length"

    private var hours: Binding<Int> {
        Binding { minutes / 60 } set: { minutes = clamp($0 * 60 + minutes % 60) }
    }

    private var rest: Binding<Int> {
        Binding { minutes % 60 / 15 * 15 } set: { minutes = clamp(minutes / 60 * 60 + $0) }
    }

    var body: some View {
        HStack(spacing: 0) {
            Picker("\(label) hours", selection: hours) {
                ForEach(range.lowerBound / 60...range.upperBound / 60, id: \.self) { Text("\($0) h").tag($0) }
            }
            Picker("\(label) minutes", selection: rest) {
                ForEach([0, 15, 30, 45], id: \.self) { Text("\($0) min").tag($0) }
            }
        }
        .pickerStyle(.wheel)
        .frame(height: 160)
    }

    private func clamp(_ value: Int) -> Int {
        min(max(value, range.lowerBound), range.upperBound)
    }
}
