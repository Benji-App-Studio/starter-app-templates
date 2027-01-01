import SwiftUI

/// Minutes moved and what they add to the donut.
struct ActivityTile: View {
    let day: Int
    let activities: [ActivityLog]
    @State private var isOpen = false

    private var minutes: Int { activities.reduce(0) { $0 + $1.minutes } }
    private var calories: Int { activities.reduce(0) { $0 + $1.calories } }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Moving").font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
            if activities.isEmpty {
                BerryView(mood: .walk, height: 92).frame(maxWidth: .infinity)
                Text("A walk makes your donut a little bigger.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.body)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("\(minutes) min").font(Theme.Typeface.number).foregroundStyle(Theme.ink)
                Text("about \(calories.formatted()) kcal").font(Theme.Typeface.callout).foregroundStyle(Theme.body)
                ForEach(activities.suffix(3)) { entry in
                    Label(entry.name, systemImage: Activity.all.first { $0.name == entry.name }?.systemImage ?? "figure.walk")
                        .font(Theme.Typeface.calloutStrong)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            Button(activities.isEmpty ? "Add" : "Add or change") { isOpen = true }
                .buttonStyle(.chip)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .frame(maxHeight: .infinity)
        .card()
        .sheet(isPresented: $isOpen) { ActivitySheet(day: day, entries: activities) }
    }
}
