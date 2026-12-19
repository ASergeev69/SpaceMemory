import Foundation

class Concentration {
    var cards = [Card]()
    private(set) var score = 0
    private(set) var theme: GameTheme
    private(set) var numberOfPairs: Int
    private(set) var hintsRemaining = 1
    
    private var faceUpCardIndices: [Int] {
        return cards.indices.filter { cards[$0].isFaceUp && !cards[$0].isMatched }
    }
    
    private var indexOfOneAndOnlyFaceUpCard: Int? {
        get {
            let indices = faceUpCardIndices
            return indices.count == 1 ? indices.first : nil
        }
        set {
            for index in cards.indices { cards[index].isFaceUp = (index == newValue) }
        }
    }
    
    init(numberOfPairsOfCards: Int, theme: GameTheme) {
        self.theme = theme
        self.numberOfPairs = numberOfPairsOfCards
        
        if theme == .numbers {
            let numberPairs = generateMathPairs(count: numberOfPairsOfCards)
            for pair in numberPairs {
                let card1 = Card(value: pair.0)
                let card2 = Card(identifier: card1.identifier, value: pair.1)
                cards += [card1, card2]
            }
        } else {
            for _ in 0..<numberOfPairsOfCards {
                let card = Card()
                cards += [card, card]
            }
        }
        shuffleCards()
    }
    
    private func generateMathPairs(count: Int) -> [(Int, Int)] {
        let target = GameTheme.targetSum
        let low = max(1, target - 9)
        let high = min(9, target - 1)
        var availablePairs: [(Int, Int)] = []
        for a in low...high {
            let b = target - a
            if a <= b { availablePairs.append((a, b)) }
        }
        while availablePairs.count < count {
            let a = Int.random(in: low...high)
            availablePairs.append((a, target - a))
        }
        return Array(availablePairs.shuffled().prefix(count))
    }

    func chooseCard(at index: Int) {
        guard !cards[index].isMatched else { return }
        
        if let matchIndex = indexOfOneAndOnlyFaceUpCard, matchIndex != index {
            if isMatch(firstIndex: matchIndex, secondIndex: index) {
                cards[matchIndex].isMatched = true
                cards[index].isMatched = true
                score += 1
            } else {
                score = max(0, score - 2)
            }
            cards[index].isFaceUp = true
        } else {
            indexOfOneAndOnlyFaceUpCard = index
        }
    }
    
    private func isMatch(firstIndex: Int, secondIndex: Int) -> Bool {
        if theme == .numbers { return cards[firstIndex].value + cards[secondIndex].value == GameTheme.targetSum }
        else { return cards[firstIndex].identifier == cards[secondIndex].identifier }
    }
    
    func shuffleCards() { cards.shuffle() }
    
    func useHint() -> [Int] {
        guard hintsRemaining > 0 else { return [] }
        hintsRemaining -= 1
        score = max(0, score - 2)
        
        let faceUp = faceUpCardIndices
        if faceUp.count == 1 {
            let first = faceUp[0]
            for i in cards.indices where i != first && !cards[i].isMatched && !cards[i].isFaceUp {
                if isMatch(firstIndex: first, secondIndex: i) { return [first, i] }
            }
        } else {
            for i in cards.indices where !cards[i].isMatched {
                for j in (i+1)..<cards.count where !cards[j].isMatched {
                    if isMatch(firstIndex: i, secondIndex: j) { return [i, j] }
                }
            }
        }
        return []
    }
    
    func text(for card: Card) -> String {
        if theme == .numbers { return "\(card.value)" }
        return theme.emojis[abs(card.identifier) % theme.emojis.count]
    }
}
