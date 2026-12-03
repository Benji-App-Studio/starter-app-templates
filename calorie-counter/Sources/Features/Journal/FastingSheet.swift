import SwiftUI

/// The fasting timer: elapsed time, the stage it has reached, a pink progress bar, and start or end.
/// Ending before the goal asks first.
struct FastingSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var confirmsEnd = false

    var body: some View {
        NavigationStack {
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                let goal = Double(model.fastingHours) * 3_600
                let elapsed = model.fastStart.map { timeline.date.timeIntervalSince($0) } ?? 0
                VStack(spacing: Theme.Spacing.lg) {
                    Text("Your fasting plan · \(model.fastingHours):\(24 - model.fastingHours)")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: 36)
                        .background(Theme.surface, in: .capsule)
                        .padding(.top, Theme.Spacing.lg)
                    Text(Duration.seconds(Int(elapsed)).formatted(.time(pattern: .hourMinuteSecond)))
                        .font(Theme.Typeface.bigNumber)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                    Label(stage(elapsed), systemImage: elapsed >= 12 * 3_600 ? "bolt.fill" : "flame.fill")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.protein)
                    Capsule().fill(Theme.surface).frame(height: 14)
                        .overlay(alignment: .leading) {
                            GeometryReader { proxy in
                                Capsule().fill(Theme.protein).frame(width: proxy.size.width * min(elapsed / goal, 1))
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                    if let start = model.fastStart {
                        VStack(spacing: Theme.Spacing.xs) {
                            row("Started", start.formatted(date: .omitted, time: .shortened))
                            row("Goal", start.addingTimeInterval(goal).formatted(date: .omitted, time: .shortened))
                        }
                        .padding(Theme.Spacing.md)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                        .padding(.horizontal, Theme.Spacing.gutter)
                    }
                    Spacer()
                    if model.fastStart == nil {
                        Button("Start fasting") { model.fastStart = .now }
                            .buttonStyle(.primary)
                    } else {
                        Button("End fasting") {
                            if elapsed < goal { confirmsEnd = true } else { model.fastStart = nil }
                        }
                        .buttonStyle(.primary)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(LinearGradient(colors: [Theme.skyTint, Theme.blush], startPoint: .top, endPoint: .bottom).ignoresSafeArea())
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .confirmationDialog("End your fast early?", isPresented: $confirmsEnd, titleVisibility: .visible) {
                Button("Yes, end it", role: .destructive) { model.fastStart = nil }
                Button("No, thanks", role: .cancel) {}
            } message: {
                Text("You have not reached your \(model.fastingHours)-hour goal yet.")
            }
            .sensoryFeedback(.impact(weight: .light), trigger: model.fastStart == nil)
        }
    }

    private func stage(_ elapsed: TimeInterval) -> String {
        switch elapsed / 3_600 {
        case ..<4: "Blood sugar settles"
        case ..<12: "Fat burn"
        default: "Ketosis"
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(Theme.muted)
            Spacer()
            Text(value).foregroundStyle(Theme.ink).fontWeight(.semibold)
        }
        .font(Theme.Typeface.body)
    }
}
