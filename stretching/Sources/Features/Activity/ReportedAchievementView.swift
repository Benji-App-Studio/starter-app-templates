import SwiftData
import SwiftUI

/// A milestone you reported: its photo, name and date, with Delete.
struct ReportedAchievementView: View {
    let item: ReportedAchievement
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var confirmsDelete = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    if let data = item.photoData {
                        PhotoThumb(data: data, side: 1200)
                            .frame(height: 320)
                            .frame(maxWidth: .infinity)
                            .clipShape(.rect(cornerRadius: Theme.Radius.card))
                            .accessibilityLabel("Your photo")
                    } else {
                        Image("noa-cheer")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 220)
                            .accessibilityHidden(true)
                    }
                    if let kind = item.kind {
                        Text(kind.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                    }
                    Text(item.date.formatted(date: .long, time: .omitted))
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
                ToolbarItem(placement: .destructiveAction) {
                    Button("Delete", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                }
            }
            .confirmationDialog("Delete this milestone?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    context.delete(item)
                    try? context.save()
                    dismiss()
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
