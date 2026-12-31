import Foundation

/// Finds courses, commands and articles by the words a dog owner would use. A title counts most, then the
/// other words people say for it, then the summary and the lessons inside.
enum LibrarySearch {
    enum Hit: Identifiable, Hashable {
        case course(Course), command(Command), article(Article)

        var id: String {
            switch self {
            case .course(let course): "course-\(course.id)"
            case .command(let command): "command-\(command.id)"
            case .article(let article): "article-\(article.id)"
            }
        }
    }

    /// Everyday words that are not in the title, by the id of the course, command or article.
    private static let alsoSaid: [String: String] = [
        "barking": "barks bark noise neighbours neighbors doorbell quiet howling",
        "leash": "lead pulling pulls walk heel harness",
        "alone": "separation anxiety crying whining home alone",
        "potty": "toilet pee poop housebreaking house training accident wee",
        "chewing": "destroying furniture shoes teething bites things",
        "nipping": "biting bite bites teeth mouthing puppy biting hands",
        "jumping": "jumps up jump on people guests visitors",
        "recall": "recall come back runs away off leash off lead ignores me",
        "social": "socialization socialisation strangers other dogs shy scared fear",
        "settle": "hyper calm down overexcited restless energy",
        "essentials": "new puppy first week supplies equipment checklist",
        "come": "recall come when called here",
        "leaveIt": "leave drop food on the ground",
        "dropIt": "drop let go give release",
        "down": "lie down lay down",
        "stay": "wait",
        "release": "free ok break",
        "touch": "target nose hand",
        "place": "bed mat go to bed",
        "highFive": "paw shake give paw",
        "sitPretty": "beg",
        "stand": "stand up up",
        "name": "attention look watch me focus",
        "bath": "wash shampoo shower",
        "nails": "claws clipping paws",
        "teeth": "dental breath",
        "fireworks": "thunder storm noise scared",
        "carRides": "travel car sick",
        "calmCorner": "crate bed",
    ]

    static func hits(for query: String) -> [Hit] {
        let words = simple(query).split(separator: " ").map(String.init)
        guard !words.isEmpty else { return [] }
        var found: [(hit: Hit, score: Int, order: Int)] = []
        func add(_ hit: Hit, id: String, title: String, summary: String, inside: String) {
            let fields = [(simple(title), 8), (alsoSaid[id] ?? "", 5), (simple(summary), 2), (simple(inside), 1)]
            var score = 0
            for word in words {
                // Every word has to be somewhere, at the start of a word, so "it" does not find "sit".
                guard let best = fields.filter({ starts($0.0, with: word) }).map(\.1).max() else { return }
                score += best
            }
            found.append((hit, score, found.count))
        }
        for course in Library.courses {
            add(.course(course), id: course.id, title: course.title, summary: course.summary,
                inside: course.lessons.map(\.title).joined(separator: " "))
        }
        for command in Library.commands {
            add(.command(command), id: command.id, title: command.title, summary: command.summary, inside: "")
        }
        for article in Library.articles {
            add(.article(article), id: article.id, title: article.title, summary: article.summary, inside: "")
        }
        return found.sorted { ($0.score, $1.order) > ($1.score, $0.order) }.map(\.hit)
    }

    private static func starts(_ text: String, with word: String) -> Bool {
        text.split(separator: " ").contains { $0.hasPrefix(word) }
    }

    /// Lower case, no accents, no punctuation.
    private static func simple(_ text: String) -> String {
        String(text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            .map { $0.isLetter || $0.isNumber ? $0 : " " })
    }
}
