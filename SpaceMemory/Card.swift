import Foundation

struct Card: Hashable {
    var isFaceUp = false
    var isMatched = false
    private(set) var identifier: Int
    var value: Int = 0
    
    static private var identifierFactory = 0
    static func getUniqueIdentifier() -> Int {
        identifierFactory += 1
        return identifierFactory
    }
    
    init(identifier: Int = Card.getUniqueIdentifier(), value: Int = 0) {
        self.identifier = identifier
        self.value = value
    }
}
