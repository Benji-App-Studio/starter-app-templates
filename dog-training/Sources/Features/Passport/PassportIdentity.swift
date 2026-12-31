import SwiftUI

/// The page with the dog's details, read from the profile.
struct PassportIdentity: View {
    let issued: Date

    @Environment(AppModel.self) private var model

    var body: some View {
        PassportPaper(title: "This is \(model.dog.name)") {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HStack(spacing: Theme.Spacing.md) {
                    DogAvatar(size: Theme.Size.smallArt)
                    field("Name", model.dog.name)
                }
                field("Breed", model.dog.breed)
                HStack(alignment: .top, spacing: Theme.Spacing.md) {
                    field("Gender", model.dog.gender == "girl" ? "Girl" : "Boy")
                    field("Age", model.dog.ageText)
                }
                field("Issued", issued.formatted(date: .long, time: .omitted))
            }
        }
    }

    private func field(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
            Text(value)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// The paper of an inside page: a heading, a faint paw print and the shade at the spine.
struct PassportPaper<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text(title)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                content
            }
            .padding(.vertical, Theme.Spacing.xl)
            .padding(.leading, Theme.Spacing.section)
            .padding(.trailing, Theme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            ZStack(alignment: .leading) {
                Theme.surface
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 210))
                    .foregroundStyle(Theme.bone.opacity(0.45))
                    .rotationEffect(.degrees(-18))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .offset(x: 40, y: 30)
                    .accessibilityHidden(true)
                LinearGradient(colors: [.black.opacity(0.13), .clear], startPoint: .leading, endPoint: .trailing).frame(width: 20)
            }
        }
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
    }
}
