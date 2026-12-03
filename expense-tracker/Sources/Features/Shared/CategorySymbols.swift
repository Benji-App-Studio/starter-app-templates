import Foundation

/// The icon grid in the category editor, each symbol with search words.
enum CategorySymbols {
    static let all: [(symbol: String, words: String)] = [
        ("cart", "groceries shop food market"), ("house", "rent home housing"), ("fork.knife", "restaurant food dining eat"),
        ("cup.and.saucer", "coffee cafe tea"), ("airplane", "travel flight trip"), ("fuelpump", "fuel gas petrol car"),
        ("car", "car taxi ride transport"), ("bus", "bus transit transport"), ("tram", "train metro transit"),
        ("bicycle", "bike cycle"), ("dumbbell", "gym fitness sport"), ("figure.run", "run sport fitness"),
        ("wifi", "internet wifi broadband"), ("phone", "phone mobile bill"), ("tv", "tv streaming television"),
        ("popcorn", "entertainment movies cinema"), ("gamecontroller", "games gaming"), ("music.note", "music concert"),
        ("book", "books reading education"), ("graduationcap", "school education tuition"), ("bag", "shopping clothes"),
        ("tshirt", "clothes fashion"), ("gift", "gift present"), ("heart", "love charity donation"),
        ("cross.case", "health medical doctor"), ("pills", "pharmacy medicine"), ("stethoscope", "doctor health"),
        ("pawprint", "pet dog cat"), ("leaf", "garden plants"), ("scissors", "hair beauty salon"),
        ("sparkles", "beauty self care"), ("bolt", "electricity utilities power"), ("drop", "water utilities"),
        ("flame", "heating gas utilities"), ("wrench.and.screwdriver", "repairs maintenance"), ("hammer", "tools diy"),
        ("beach.umbrella", "vacation holiday beach"), ("bed.double", "hotel stay"), ("baby", "kids baby childcare"),
        ("figure.2.and.child.holdinghands", "family kids"), ("creditcard", "card debt payment"), ("banknote", "cash money"),
        ("dollarsign", "salary income pay"), ("percent", "investments interest"), ("chart.line.uptrend.xyaxis", "stocks invest"),
        ("laptopcomputer", "freelance work computer"), ("briefcase", "work business"), ("building.columns", "bank tax"),
        ("doc.text", "bills documents insurance"), ("umbrella", "insurance"), ("shield", "insurance protection"),
        ("wineglass", "drinks bar"), ("birthday.cake", "birthday party"), ("camera", "photo hobby"),
        ("paintbrush", "art hobby"), ("cloud", "subscriptions cloud"), ("repeat", "subscriptions recurring"),
        ("star", "favorite other"), ("tag", "other misc"), ("ellipsis", "other misc"),
    ]

    static func search(_ query: String) -> [String] {
        let trimmed = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !trimmed.isEmpty else { return all.map(\.symbol) }
        return all.filter { $0.words.contains(trimmed) || $0.symbol.contains(trimmed) }.map(\.symbol)
    }
}
