import Foundation

struct Card: Hashable {

    var hashValue: Int { return identifier }

    static func ==(lhs: Card, rhs: Card) -> Bool {
        return lhs.identifier == rhs.identifier
    }

    var isFaceUp = false
    var isMatched = false
    private(set) var value: Int     // число на карте (нужно только для темы «Цифры»)
    private var identifier: Int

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
