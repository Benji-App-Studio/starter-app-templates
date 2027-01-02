import Foundation

/// The routines. The ids are saved with the days. Each pose has its own clip of Posy.
enum RoutineLibrary {
    static let all: [Routine] = [
        Routine(id: "cramp-relief", title: "Ease cramps", text: "Three supported poses for the belly and the lower back.", note: "Take a pillow.",
                steps: [
                    .init(name: "Child's pose", cue: "Knees wide, a pillow under your chest. Your belly gets soft with every breath.", seconds: 60, show: .posy(.child)),
                    .init(name: "Open knees", cue: "Lean back on a pillow, feet together, knees fall open. Hands on your belly.", seconds: 60, show: .posy(.bound)),
                    .init(name: "Knees to chest", cue: "Lie down, hug both knees and rock a little from side to side.", seconds: 60, show: .posy(.knees)),
                ], isFree: true, phases: [.period]),
        Routine(id: "pms-stretch", title: "Loosen up before your period", text: "For a stiff back and a bloated belly.", note: "You need only the floor.",
                steps: [
                    .init(name: "Cat and cow", cue: "On hands and knees. Breathe out and make your back round, breathe in and look up.", seconds: 60, show: .posy(.catcow)),
                    .init(name: "Side bend", cue: "Kneel, one arm over your head, lean away. Change sides halfway.", seconds: 60, show: .posy(.side)),
                    .init(name: "Lying twist", cue: "On your back, both knees to one side, look to the other. Change sides halfway.", seconds: 60, show: .posy(.twist)),
                ], phases: [.after]),
        Routine(id: "wind-down", title: "Wind down for sleep", text: "A slower breath, tired legs, and then nothing at all.", note: "In bed or near a wall.",
                steps: [
                    .init(name: "Breathe with your flower", cue: "It opens: breathe in. It rests: hold. It closes: breathe out.", seconds: 64, show: .breath),
                    .init(name: "Legs up the wall", cue: "Lie down, legs up against the wall or the pillows of your bed. Arms loose beside you.", seconds: 60, show: .posy(.legs)),
                    .init(name: "Body scan", cue: "Go from your toes to your head in your mind, and let each part get heavy.", seconds: 90, show: .posy(.sleep)),
                ], phases: [.after, .period]),
        Routine(id: "energy-flow", title: "Wake up your body", text: "For the days when your energy comes back.", note: "Stand on a mat or a carpet.",
                steps: [
                    .init(name: "Sun reach", cue: "Stand tall. Breathe in, arms up. Breathe out, arms down.", seconds: 60, show: .posy(.reach)),
                    .init(name: "Chair", cue: "Arms forward, sit back as if there was a chair, and stand up again. Weight on your heels.", seconds: 45, show: .posy(.chair)),
                    .init(name: "Cat and cow", cue: "On hands and knees. Round on the way out, open on the way in.", seconds: 60, show: .posy(.catcow)),
                ], phases: [.before, .fertile, .bloom]),
    ]

    static func sorted(for phase: CycleBook.Phase?) -> [Routine] {
        guard let phase else { return all }
        return all.filter { $0.phases.contains(phase) } + all.filter { !$0.phases.contains(phase) }
    }
}
