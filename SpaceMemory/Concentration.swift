import Foundation

// Модель игры (MVC: Model). UIKit сюда не импортируется.
struct Concentration {

    enum MatchMode {
        case identical      // пара — две одинаковые карты
        case sum(Int)       // пара — две карты с заданной суммой
    }

    private(set) var cards = [Card]()
    private(set) var score = 0
    private(set) var flipCount = 0
    private(set) var hintsLeft = 2
    let mode: MatchMode

    var isFinished: Bool {
        return cards.allSatisfy { $0.isMatched }
    }

    // Вычисляемое свойство с get и set (лекция 4)
    private var indexOfTheOneAndOnlyFaceUpCard: Int? {
        get {
            return cards.indices.filter { cards[$0].isFaceUp }.oneAndOnly
        }
        set {
            for index in cards.indices {
                cards[index].isFaceUp = (index == newValue)
            }
        }
    }

    init(numberOfPairsOfCards: Int, mode: MatchMode) {
        assert(numberOfPairsOfCards > 0, "Concentration.init(\(numberOfPairsOfCards)): нужна хотя бы одна пара")
        self.mode = mode
        for pairIndex in 0..<numberOfPairsOfCards {
            switch mode {
            case .identical:
                let card = Card()
                cards += [card, card]
            case .sum(let target):
                let low = max(1, target - 9)
                let high = min(9, target - 1)
                let first = low + pairIndex % (high - low + 1)
                cards += [Card(value: first), Card(value: target - first)]
            }
        }
        cards.shuffle()
    }

    mutating func chooseCard(at index: Int) {
        assert(cards.indices.contains(index), "Concentration.chooseCard(at: \(index)): такой карты нет")
        guard !cards[index].isMatched else { return }

        if let matchIndex = indexOfTheOneAndOnlyFaceUpCard {
            if matchIndex == index { return }
            flipCount += 1
            if isPair(matchIndex, index) {
                cards[matchIndex].isMatched = true
                cards[index].isMatched = true
                score += 2
            } else {
                // штраф только за карты, которые уже видели раньше
                if cards[index].wasSeen { score -= 1 }
                if cards[matchIndex].wasSeen { score -= 1 }
            }
            cards[index].isFaceUp = true
            cards[index].wasSeen = true
            cards[matchIndex].wasSeen = true
        } else {
            flipCount += 1
            indexOfTheOneAndOnlyFaceUpCard = index
        }
    }

    mutating func hint() -> (Int, Int)? {
        guard hintsLeft > 0 else { return nil }
        let candidates = cards.indices.filter { !cards[$0].isMatched }
        for i in candidates {
            for j in candidates where j > i && isPair(i, j) {
                hintsLeft -= 1
                score -= 1
                return (i, j)
            }
        }
        return nil
    }

    mutating func shuffle() {
        cards.shuffle()
    }

    private func isPair(_ first: Int, _ second: Int) -> Bool {
        switch mode {
        case .identical:
            return cards[first] == cards[second]
        case .sum(let target):
            return cards[first].value + cards[second].value == target
        }
    }
}
