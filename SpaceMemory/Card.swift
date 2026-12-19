import Foundation

// Модель одной карты. Две карты одной пары — это копии одной структуры
// с одинаковым identifier (как на лекции 3).
struct Card: Hashable {
    var isFaceUp = false
    var isMatched = false
    var wasSeen = false
    let value: Int
    private let identifier: Int

    static func == (lhs: Card, rhs: Card) -> Bool {
        return lhs.identifier == rhs.identifier
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(identifier)
    }

    private static var identifierFactory = 0

    private static func getUniqueIdentifier() -> Int {
        identifierFactory += 1
        return identifierFactory
    }

    init(value: Int = 0) {
        self.identifier = Card.getUniqueIdentifier()
        self.value = value
    }
}
