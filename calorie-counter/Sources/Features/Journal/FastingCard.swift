import SwiftUI

/// Shown when fasting is on: the eating window, or the fast under way with its progress.
struct FastingCard: View {
    @Environment(AppModel.self) private var model
    let onOpen: () -> Void

    var body: some View {
        TimelineView(.periodic(from: .now, by: 30)) { timeline in
            let goal = Double(model.fastingHours) * 3_600
            let elapsed = model.fastStart.map { timeline.date.timeIntervalSince($0) } ?? 0
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    HStack {
                        Label(model.fastStart == nil ? "Eating window" : "Fasting", systemImage: model.fastStart == nil ? "fork.knife" : "flame.fill")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(model.fastStart == nil ? Theme.carbs : Theme.protein)
                        Spacer()
                        Text("\(model.fastingHours):\(24 - model.fastingHours)")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                    if model.fastStart != nil {
                        Capsule().fill(Theme.track).frame(height: 8)
                            .overlay(alignment: .leading) {
                                GeometryReader { proxy in
                                    Capsule().fill(Theme.protein).frame(width: proxy.size.width * min(elapsed / goal, 1))
                                }
                            }
                        Text("\(Duration.seconds(Int(elapsed)).formatted(.time(pattern: .hourMinute))) of \(model.fastingHours) h")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.body)
                            .monospacedDigit()
                    } else {
                        Text("Start your fast after your last meal.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.body)
                    }
                }
                .padding(Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            }
            .buttonStyle(.plain)
        }
    }
}
