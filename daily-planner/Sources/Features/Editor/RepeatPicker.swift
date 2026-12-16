import SwiftUI

/// Once, Daily, Weekly, Monthly on a segmented track. Anything but Once is Pro; a locked choice
/// opens the paywall.
struct RepeatPicker: View {
    @Binding var selection: RepeatRule
    let color: Color
    let locked: Bool
    let onLocked: () -> Void

    var body: some View {
        SegmentTrack(options: RepeatRule.allCases, selection: $selection, color: color,
                     isLocked: { locked && $0 != .once }, onLocked: onLocked,
                     title: { $0.title })
    }
}
