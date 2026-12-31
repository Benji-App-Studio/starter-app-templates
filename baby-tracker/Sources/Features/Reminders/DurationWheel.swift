import SwiftUI

/// Hours and minutes as two wheels side by side, in 15 minute steps, kept inside `range`.
struct DurationWheel: View {
    @Binding var minutes: Int
    var range: ClosedRange<Int> = 0...(12 * 60 + 45)
    var label = "Length"

    var body: some View {
        HStack(spacing: 0) {
            Picker("\(label) hours", selection: $minutes.wholeHours) {
                ForEach(range.lowerBound / 60...range.upperBound / 60, id: \.self) { Text("\($0) h").tag($0) }
            }
            Picker("\(label) minutes", selection: $minutes.quarterHour) {
                ForEach([0, 15, 30, 45], id: \.self) { Text("\($0) min").tag($0) }
            }
        }
        .pickerStyle(.wheel)
        .frame(height: 160)
        .onChange(of: minutes) { minutes = min(max(minutes, range.lowerBound), range.upperBound) }
    }
}
