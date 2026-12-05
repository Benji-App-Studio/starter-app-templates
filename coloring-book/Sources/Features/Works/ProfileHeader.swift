import SwiftUI

/// The top of My Work: an initial in a circle, the name (tap to change), and three counts.
/// The reference shows followers here; this app has no accounts, so the counts are your own.
struct ProfileHeader: View {
    let works: Int
    let finished: Int
    let favorites: Int
    let onEditName: () -> Void

    @Environment(AppModel.self) private var model

    private var name: String { model.profileName.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Button(action: onEditName) {
                VStack(spacing: Theme.Spacing.sm) {
                    Circle()
                        .fill(Theme.accentSoft)
                        .frame(width: 84, height: 84)
                        .overlay {
                            if let initial = name.first {
                                Text(String(initial).uppercased())
                                    .font(.system(size: 36, weight: .bold, design: .rounded))
                                    .foregroundStyle(Theme.accent)
                            } else {
                                Image(systemName: "paintbrush.pointed.fill")
                                    .font(.system(size: 30))
                                    .foregroundStyle(Theme.accent)
                            }
                        }
                    Text(name.isEmpty ? "Add your name" : name)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(name.isEmpty ? Theme.secondary : Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(name.isEmpty ? "Add your name" : "\(name), change name")

            HStack(spacing: 0) {
                count(works, "Works")
                count(finished, "Finished")
                count(favorites, "Favorites")
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func count(_ value: Int, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value, format: .number)
                .font(Theme.Typeface.section)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(value)))
                .animation(Motion.step, value: value)
            Text(label)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
