import SwiftData
import SwiftUI

/// Profile: photo, name and age, the check-in card, your results and the tests you liked.
struct ProfileView: View {
    @Environment(AppModel.self) private var model
    @Environment(ProfileStore.self) private var profile
    @Query(sort: \TestRecord.startedAt, order: .reverse) private var records: [TestRecord]
    @State private var edits = false

    var body: some View {
        let results = latestResults
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    VStack(spacing: Theme.Spacing.xs) {
                        AvatarView(photo: profile.photo, name: model.profileName)
                        Text(model.displayName)
                            .font(Theme.Typeface.heading)
                            .padding(.top, Theme.Spacing.xxs)
                            .foregroundStyle(Theme.ink)
                        if let age = model.ageRange {
                            Text("Age \(age)")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                        }
                        Button { edits = true } label: {
                            VStack(spacing: 2) {
                                Image(systemName: "pencil")
                                    .font(.system(.subheadline, weight: .semibold))
                                Text("Edit profile")
                                    .font(Theme.Typeface.tiny.weight(.medium))
                            }
                            .foregroundStyle(Theme.ink)
                            .padding(Theme.Spacing.xs)
                            .frame(minWidth: Theme.Size.editButton.width, minHeight: Theme.Size.editButton.height)
                            .dynamicTypeSize(...Theme.Size.fixedControlType)
                            .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.small + 2))
                        }
                        .buttonStyle(PressStyle())
                    }
                    CheckInCard()
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "Your Results")
                        if results.isEmpty {
                            Text("Finished tests and quizzes will show their results here.")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                        }
                        ForEach(results, id: \.test.id) { item in
                            Button { model.open(item.test) } label: {
                                HStack(spacing: Theme.Spacing.sm) {
                                    Image(item.test.cover)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 52, height: 52)
                                        .clipShape(.rect(cornerRadius: Theme.Radius.small))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.test.title)
                                            .font(Theme.Typeface.caption)
                                            .foregroundStyle(Theme.secondary)
                                        Text(item.outcome.headline)
                                            .font(Theme.Typeface.headline)
                                            .foregroundStyle(Theme.ink)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundStyle(Theme.secondary)
                                }
                                .card(padding: Theme.Spacing.sm)
                            }
                            .buttonStyle(PressStyle())
                        }
                    }
                    if !model.likedTests.isEmpty {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            SectionHeader(title: "Tests You Liked")
                            FlowLayout(spacing: Theme.Spacing.xs) {
                                ForEach(TestCatalog.tests(model.likedTests)) { test in
                                    Chip(title: test.title, isOn: false) { model.open(test) }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .paperBackground()
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) { TabTitle("Profile") }
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink { SettingsView() } label: {
                        Image(systemName: "gearshape.fill")
                            .foregroundStyle(Theme.accent)
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .sheet(isPresented: $edits) {
                ProfileEditView().toastHost()
            }
        }
    }

    /// The newest finished result for each test.
    private var latestResults: [(test: TestDefinition, outcome: TestOutcome)] {
        var seen = Set<String>()
        return records.filter(\.isComplete).compactMap { record in
            guard !seen.contains(record.testID), let test = TestCatalog.test(record.testID),
                  let outcome = record.outcomeID.flatMap({ id in test.outcomes.first { $0.id == id } }) else { return nil }
            seen.insert(record.testID)
            return (test, outcome)
        }
    }
}
