import Foundation

/// The guided routines on Self Care. The first is free; the rest open with Pro.
enum RoutineLibrary {
    static let all: [Routine] = [
        Routine(
            id: "cramp-relief",
            title: "3 easy poses to ease cramps",
            summary: "Slow, supported poses that relax the belly and lower back when cramps start.",
            note: "A pillow or folded blanket helps.",
            section: "Ease cramps",
            tint: 0xFDE3EA, tintDark: 0x43222F,
            poses: [
                RoutinePose(name: "Supported child's pose", cue: "Knees wide, a pillow under your chest. Let your belly soften with each breath.", seconds: 60),
                RoutinePose(name: "Reclined bound angle", cue: "Lie back, soles of the feet together, knees falling open. Hands rest on your belly.", seconds: 60),
                RoutinePose(name: "Knees to chest", cue: "Hug both knees in and rock gently side to side to release the lower back.", seconds: 60),
            ],
            isFree: true
        ),
        Routine(
            id: "pms-stretch",
            title: "Gentle PMS stretch",
            summary: "Five minutes to loosen the hips and shoulders when bloating and tension build.",
            note: "No equipment needed.",
            section: "Hormone balance",
            tint: 0xEDE8FB, tintDark: 0x2C2548,
            poses: [
                RoutinePose(name: "Cat and cow", cue: "On hands and knees, round and arch the back slowly with your breath.", seconds: 60),
                RoutinePose(name: "Low lunge", cue: "Step one foot forward, sink the hips, lift the chest. Switch sides halfway.", seconds: 60),
                RoutinePose(name: "Seated side bend", cue: "Sit tall, reach one arm overhead and lean away. Switch sides halfway.", seconds: 60),
                RoutinePose(name: "Supine twist", cue: "Lie down, drop both knees to one side, look the other way. Switch halfway.", seconds: 60),
                RoutinePose(name: "Legs up the wall", cue: "Rest your legs against a wall and breathe into your belly.", seconds: 60),
            ]
        ),
        Routine(
            id: "wind-down",
            title: "Wind down for sleep",
            summary: "A calm sequence before bed to slow the breath and quiet a busy mind.",
            note: "Do it in bed or on a mat.",
            section: "Sleep",
            tint: 0xE4EEFB, tintDark: 0x1F2C44,
            poses: [
                RoutinePose(name: "Box breathing", cue: "Breathe in for four, hold for four, out for four, hold for four.", seconds: 60),
                RoutinePose(name: "Happy baby", cue: "Hold the outsides of your feet, knees towards your armpits, and relax.", seconds: 60),
                RoutinePose(name: "Body scan", cue: "Notice each part of your body from toes to head and let it go heavy.", seconds: 90),
            ]
        ),
        Routine(
            id: "energy-flow",
            title: "Morning energy flow",
            summary: "A light flow for the follicular days, when energy is rising.",
            note: "A mat helps.",
            section: "Move",
            tint: 0xFDEFD9, tintDark: 0x3B2B1B,
            poses: [
                RoutinePose(name: "Sun reach", cue: "Stand tall, sweep the arms up and fold forward. Repeat slowly.", seconds: 60),
                RoutinePose(name: "Chair pose", cue: "Sit back as if into a chair, arms up, weight in the heels.", seconds: 45),
                RoutinePose(name: "Warrior two", cue: "Wide stance, front knee bent, arms long. Switch sides halfway.", seconds: 60),
                RoutinePose(name: "Standing fold", cue: "Fold forward with soft knees and let the head hang.", seconds: 45),
            ]
        ),
    ]

    static func routine(_ id: String) -> Routine? {
        all.first { $0.id == id }
    }
}
