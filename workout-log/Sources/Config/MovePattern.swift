/// A kind of movement a training day asks for. Each lists the exercises that do the job, the best one
/// first; the plan takes the first one the person has the equipment for.
enum MovePattern: Sendable {
    case squat, hinge, legPress, legCurl, legExtension, calves
    case press, inclinePress, fly, overhead, lateral
    case pulldown, row, rearDelt
    case curl, secondCurl, triceps, secondTriceps
    case core, secondCore

    var choices: [String] {
        switch self {
        case .squat: ["squat", "goblet-squat", "kettlebell-goblet-squat", "bodyweight-squat"]
        case .hinge: ["romanian-deadlift", "deadlift", "dumbbell-romanian-deadlift", "kettlebell-swing", "glute-bridge"]
        case .legPress: ["leg-press", "bulgarian-split-squat", "lunge", "bodyweight-squat"]
        case .legCurl: ["leg-curl", "hip-thrust", "glute-bridge", "lunge"]
        case .legExtension: ["leg-extension", "front-squat", "lunge", "bodyweight-squat"]
        case .calves: ["calf-raise"]
        case .press: ["bench-press", "dumbbell-press", "push-up"]
        case .inclinePress: ["incline-dumbbell-press", "incline-bench-press", "push-up"]
        case .fly: ["chest-fly", "dip", "push-up"]
        case .overhead: ["overhead-press", "dumbbell-shoulder-press", "pike-push-up"]
        case .lateral: ["lateral-raise", "band-pull-apart", "pike-push-up"]
        case .pulldown: ["lat-pulldown", "pull-up", "band-pulldown", "superman"]
        case .row: ["barbell-row", "seated-cable-row", "dumbbell-row", "band-row", "reverse-snow-angel"]
        case .rearDelt: ["face-pull", "rear-delt-fly", "band-pull-apart", "reverse-snow-angel"]
        case .curl: ["biceps-curl", "band-curl"]
        case .secondCurl: ["hammer-curl", "preacher-curl", "band-curl"]
        case .triceps: ["triceps-pushdown", "overhead-triceps-extension", "bench-dip", "diamond-push-up"]
        case .secondTriceps: ["skull-crusher", "overhead-triceps-extension", "diamond-push-up"]
        case .core: ["hanging-knee-raise", "lying-leg-raise"]
        case .secondCore: ["plank"]
        }
    }
}
