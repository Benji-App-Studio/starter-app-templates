import SwiftUI

/// Picks what a session is for, and keeps the list: add a tag in your own words, or edit the list
/// to take some off. Used for the next session, a running one, and a past one in the book.
struct TagCard: View {
    @Environment(RoomStore.self) private var room
    let selected: String?
    let onPick: (String?) -> Void
    let onClose: () -> Void
    @State private var name = ""
    @State private var isEditing = false
    @FocusState private var nameFocused: Bool

    private static let columns = [GridItem(.flexible(), spacing: Theme.Spacing.xs), GridItem(.flexible(), spacing: Theme.Spacing.xs)]

    var body: some View {
        CardShell(title: "WHAT ARE WE BAKING FOR?", onClose: onClose) {
            LazyVGrid(columns: Self.columns, spacing: Theme.Spacing.xs) {
                if !isEditing { chip(nil) }
                ForEach(room.state.tags, id: \.self) { chip($0) }
            }
            if room.state.tags.count < TagConfig.limit {
                HStack(spacing: Theme.Spacing.xs) {
                    field
                    Button("ADD", action: add)
                        .buttonStyle(.compact(.sage, height: Theme.Size.smallButton, minWidth: Theme.Size.hit))
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            Button { isEditing.toggle() } label: {
                Text(isEditing ? "DONE EDITING" : "EDIT THE LIST")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.inkSoft)
                    .underline()
                    .frame(minHeight: Theme.Size.hit)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
        }
        .animation(Motion.quick, value: isEditing)
        .animation(Motion.quick, value: room.state.tags)
    }

    private func chip(_ tag: String?) -> some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous)
        let isPicked = tag == selected && !isEditing
        return Button {
            if isEditing, let tag { room.removeTag(tag) } else { onPick(tag) }
        } label: {
            HStack(spacing: Theme.Spacing.xs) {
                if let tag { TagDot(color: room.color(of: tag)) }
                Text(tag ?? TagConfig.none)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Typeface.fit)
                if isEditing {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Theme.coral)
                }
            }
            .padding(.horizontal, Theme.Spacing.xs)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
            .background(shape.fill(isPicked ? Theme.honey : Theme.creamDeep))
            .overlay(shape.strokeBorder(Theme.ink, lineWidth: isPicked ? Theme.Stroke.ink : Theme.Stroke.thin))
            .contentShape(shape)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(isEditing ? "Remove \((tag ?? "").capitalized)" : (tag ?? TagConfig.none).capitalized)
        .accessibilityAddTraits(isPicked ? .isSelected : [])
    }

    private var field: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.field, style: .continuous)
        return TextField("", text: $name, prompt: Text("NEW TAG").foregroundStyle(Theme.inkSoft))
            .font(Theme.Typeface.label)
            .foregroundStyle(Theme.ink)
            .textInputAutocapitalization(.characters)
            .autocorrectionDisabled()
            .submitLabel(.done)
            .focused($nameFocused)
            .onSubmit(add)
            .onChange(of: name) { _, new in
                if new.count > TagConfig.nameLimit { name = String(new.prefix(TagConfig.nameLimit)) }
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.hit)
            .background(shape.fill(Theme.paper))
            .overlay(shape.strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
            .accessibilityLabel("New tag")
    }

    private func add() {
        guard let tag = room.addTag(name) else { return }
        name = ""
        nameFocused = false
        onPick(tag)
    }
}
