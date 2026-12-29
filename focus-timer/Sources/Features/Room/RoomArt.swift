import SwiftUI

/// An isometric room with its furniture, drawn back to front, and optionally the pet and the
/// markers of decorate mode. Item positions are fractions of the room art, so it scales cleanly.
/// While it is dark, lamps keep glowing over the dimmed room.
struct RoomArt: View {
    var place = RoomPlace.bakery
    let items: [DecorItem]
    var pet: (skin: Skin, pose: Pose)?
    var isDark = false
    /// The slot being furnished. Nil outside decorate mode.
    var slot: RoomSlot?
    var onSlot: (RoomSlot) -> Void = { _ in }
    var onItem: () -> Void = {}
    var onPet: () -> Void = {}
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The pet stands between the rug and the front furniture.
    private static let petDepth = 4
    private static let petCenter = CGPoint(x: 0.5, y: 0.6)

    var body: some View {
        Image(decorative: place.art)
            .resizable()
            .scaledToFit()
            .overlay {
                GeometryReader { proxy in
                    ZStack(alignment: .topLeading) {
                        ForEach(layers) { layer in
                            layerView(layer, in: proxy.size)
                        }
                    }
                }
            }
            .modifier(Dimmed(on: isDark))
            .overlay {
                GeometryReader { proxy in
                    if isDark {
                        ForEach(items.filter { $0.glow != nil }) { item in
                            glow(item, in: proxy.size)
                        }
                        .transition(.opacity)
                    }
                    if slot != nil {
                        ForEach(RoomSlot.allCases) { spot in
                            marker(spot, in: proxy.size)
                        }
                    }
                }
                .animation(Motion.tint, value: isDark)
            }
            .accessibilityElement(children: slot == nil ? .ignore : .contain)
            .accessibilityLabel(slot == nil ? summary : "")
            .accessibilityAction(named: "Pat the pet") { if pet != nil { onPet() } }
    }

    private var layers: [Layer] {
        var all = items.map { Layer.item($0) }
        if pet != nil { all.append(.pet) }
        return all.sorted { $0.depth < $1.depth }
    }

    @ViewBuilder
    private func layerView(_ layer: Layer, in size: CGSize) -> some View {
        switch layer {
        case .item(let item):
            FurnitureView(item: item, width: item.slot.width * size.width, onTap: onItem)
                .transition(Motion.popTransition(from: Motion.placeFrom, reduceMotion: reduceMotion))
                .position(x: item.slot.center.x * size.width, y: item.slot.center.y * size.height)
        case .pet:
            if let pet {
                PetView(skin: pet.skin, pose: pet.pose, size: Theme.Size.roomPet * size.width * 1.4)
                    .contentShape(Rectangle())
                    .onTapGesture(perform: onPet)
                    .position(x: Self.petCenter.x * size.width, y: Self.petCenter.y * size.height)
            }
        }
    }

    /// Lamplight over the piece, sized to it and centred on its lamp.
    private func glow(_ item: DecorItem, in size: CGSize) -> some View {
        let width = item.slot.width * size.width
        return Image(decorative: item.art)
            .resizable()
            .scaledToFit()
            .frame(width: width)
            .hidden()
            .overlay {
                GeometryReader { proxy in
                    let reach = max(width, size.width * 0.3)
                    Ellipse()
                        .fill(EllipticalGradient(colors: [Theme.glow.opacity(0.55), Theme.glow.opacity(0)]))
                        .frame(width: reach * 1.3, height: size.width * 0.38)
                        .position(x: proxy.size.width / 2, y: proxy.size.height * (item.glow ?? 0.5))
                        .blendMode(.plusLighter)
                }
            }
            .position(x: item.slot.center.x * size.width, y: item.slot.center.y * size.height)
            .allowsHitTesting(false)
    }

    private func marker(_ spot: RoomSlot, in size: CGSize) -> some View {
        SlotMarker(filled: items.contains { $0.slot == spot }, selected: spot == slot) { onSlot(spot) }
            .transition(Motion.popTransition(from: Motion.markerFrom, reduceMotion: reduceMotion))
            .position(x: spot.marker.x * size.width, y: spot.marker.y * size.height)
            .accessibilityLabel("Decorate \(spot.title.lowercased())")
            .accessibilityAddTraits(spot == slot ? .isSelected : [])
    }

    private var summary: String {
        items.isEmpty ? "An empty room" : "Room with " + items.map { $0.name.lowercased() }.joined(separator: ", ")
    }

    private enum Layer: Identifiable {
        case item(DecorItem)
        case pet

        var id: String {
            switch self {
            case .item(let item): item.id
            case .pet: "pet"
            }
        }

        var depth: Int {
            switch self {
            case .item(let item): item.slot.depth
            case .pet: RoomArt.petDepth
            }
        }
    }
}
