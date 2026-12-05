import SwiftUI

/// Every topic by section, with how many lines it holds. Read-only: opened from onboarding.
struct TopicListSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(LibrarySection.allCases) { section in
                    Section(section.title) {
                        ForEach(LibraryCategory.inSection(section)) { topic in
                            LabeledContent {
                                Text("\(AffirmationLibrary.lines(in: topic.id).count)")
                                    .monospacedDigit()
                                    .foregroundStyle(Theme.muted)
                            } label: {
                                Label {
                                    Text(topic.title)
                                } icon: {
                                    Image(topic.tileImage)
                                        .resizable()
                                        .frame(width: 30, height: 30)
                                        .clipShape(.rect(cornerRadius: 7))
                                }
                            }
                        }
                    }
                }
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Topics")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDragIndicator(.visible)
    }
}
