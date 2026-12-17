import SwiftUI

/// Today's workout as a row of numbered stops joined by a line: done stops turn green with a
/// tick, the next one wears the accent ring, the rest wait on the track.
struct WorkoutPath: View {
    let total: Int
    let done: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<total, id: \.self) { index in
                if index > 0 {
                    Capsule()
                        .fill(index <= done ? Theme.success : Theme.track)
                        .frame(height: Theme.Size.progressBar / 2)
                        .frame(maxWidth: .infinity)
                }
                stop(index)
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(min(done, total)) of \(total) games done")
    }

    private func stop(_ index: Int) -> some View {
        let isDone = index < done
        let isNext = index == done
        return ZStack {
            Circle()
                .fill(isDone ? Theme.success : Theme.surface)
            Circle()
                .strokeBorder(isNext ? Theme.accent : (isDone ? .clear : Theme.hairline), lineWidth: Theme.Stroke.selected)
            if isDone {
                Image(systemName: "checkmark")
                    .font(.footnote.weight(.heavy))
                    .foregroundStyle(.white)
            } else {
                Text("\(index + 1)")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(isNext ? Theme.accent : Theme.muted)
            }
        }
        .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
    }
}
