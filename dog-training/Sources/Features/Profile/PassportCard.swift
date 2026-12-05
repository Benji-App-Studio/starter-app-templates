import SwiftUI

/// The training passport on the profile: issued on the day of the pledges, with a stamp for every
/// finished course. Before the pledges it says where to find them.
struct PassportCard: View {
    let progress: TrainingProgress

    @Environment(AppModel.self) private var model

    private var stamps: Int { Library.courses.filter(progress.isDone).count }

    var body: some View {
        if let issued = model.passportIssued {
            NavigationLink {
                PassportView(progress: progress, issued: issued)
            } label: {
                content(title: "Training passport",
                        detail: "Issued \(issued.formatted(date: .abbreviated, time: .omitted)) · \(stamps) of \(Library.courses.count) stamps",
                        showsChevron: true)
            }
            .buttonStyle(PressStyle())
        } else {
            content(title: "Training passport",
                    detail: "Take the five pledges in My plan and \(model.dog.name)'s passport is issued.",
                    showsChevron: false)
        }
    }

    private func content(title: String, detail: String, showsChevron: Bool) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            Mascot(pose: .trophy, size: Theme.Size.thumb)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.caramelSoft, in: .rect(cornerRadius: Theme.Radius.card))
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}
