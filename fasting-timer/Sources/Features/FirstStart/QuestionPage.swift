import SwiftUI

/// One question on the panel.
struct QuestionPage<Content: View>: View {
    let title: String
    let note: String
    let onBack: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                BackButton(action: onBack)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(note)
                        .font(Theme.Typeface.note)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.bottom, Theme.Spacing.xxs)
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
    }
}

struct BackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.left")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Theme.ink)
                .frame(width: 40, height: 40)
                .background(Theme.card, in: .circle)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .contentShape(.circle)
        }
        .buttonStyle(SinkStyle())
        .padding(.leading, -2)
        .accessibilityLabel("Back")
    }
}

/// A clock time that is kept as minutes after midnight.
struct TimeCard: View {
    let name: String
    let key: String
    let usual: Int
    @Environment(AppModel.self) private var model
    @State private var time = Date.now

    var body: some View {
        DatePicker(name, selection: $time, displayedComponents: .hourAndMinute)
            .datePickerStyle(.wheel)
            .labelsHidden()
            .frame(maxWidth: .infinity)
            .frame(height: 156)
            .clipped()
            .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
            .onAppear {
                let minutes = model.answers[key].flatMap(Int.init) ?? usual
                time = FastCalendar.time(hour: minutes / 60, minute: minutes % 60)
            }
            .onChange(of: time) {
                let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
                model.setAnswer("\((parts.hour ?? 0) * 60 + (parts.minute ?? 0))", for: key)
            }
    }
}

/// What the two times say.
struct GapCard: View {
    let hours: Double

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            MiniCandle(height: 10 + CGFloat(hours) * 0.9, width: 18, isLit: true)
                .frame(width: 30, height: 56, alignment: .bottom)
            Text("You already go \(FastFormat.duration(hours * 3600)) without food.")
                .font(Theme.Typeface.strong)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(value: hours))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
        .animation(Motion.amount, value: hours)
        .accessibilityElement(children: .combine)
    }
}

struct NameField: View {
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @State private var name = ""
    @FocusState private var isTyping: Bool

    var body: some View {
        TextField("Name", text: $name)
            .font(Theme.Typeface.title)
            .foregroundStyle(Theme.ink)
            .textContentType(.givenName)
            .textInputAutocapitalization(.words)
            .autocorrectionDisabled()
            .submitLabel(.continue)
            .focused($isTyping)
            .onSubmit(onDone)
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(minHeight: 66)
            .background(Theme.card, in: .rect(cornerRadius: 22))
            .onAppear { name = model.profile.name }
            .onChange(of: name) {
                let clean = String(name.trimmingCharacters(in: .whitespaces).prefix(40))
                model.setAnswer(clean.isEmpty ? nil : clean, for: Profile.Key.name)
            }
            .onDisappear { isTyping = false }
            .task {
                try? await Task.sleep(for: .milliseconds(650))
                isTyping = true
            }
    }
}
