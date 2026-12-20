import Foundation

struct Concentration {

    private(set) var cards = [Card]()
    private(set) var score = 0
    private(set) var hintsLeft = 1
    private let targetSum: Int?

    private var indexOfTheOneAndOnlyFaceUpCard: Int? {
        get {
            return cards.indices.filter { cards[$0].isFaceUp && !cards[$0].isMatched }.oneAndOnly
        }
        set(newValue) {
            for index in cards.indices where !cards[index].isMatched {
                cards[index].isFaceUp = (index == newValue)
            }
        }
    }

    // открыты две несовпавшие карты — ждём, пока контроллер их закроет
    var isWaitingForFlipDown: Bool {
        return cards.indices.filter { cards[$0].isFaceUp && !cards[$0].isMatched }.count == 2
    }

    var isFinished: Bool {
        return cards.allSatisfy { $0.isMatched }
    }

    init(numberOfPairsOfCards: Int, targetSum: Int? = nil) {
        assert(numberOfPairsOfCards > 0,
               "Concentration.init(\(numberOfPairsOfCards)): you must have at least one pair of cards")
        self.targetSum = targetSum
        for pairIndex in 0..<numberOfPairsOfCards {
            if let sum = targetSum {
                // пары чисел: 1+9, 2+8, 3+7, 4+6, 5+5, дальше по кругу
                let first = pairIndex % (sum / 2) + 1
                cards += [Card(value: first), Card(value: sum - first)]
            } else {
                let card = Card()
                cards += [card, card]
            }
        }
        cards.shuffle()
    }

    mutating func chooseCard(at index: Int) {
        assert(cards.indices.contains(index),
               "Concentration.chooseCard(at: \(index)): chosen index not in the cards")
        guard !cards[index].isMatched, !cards[index].isFaceUp, !isWaitingForFlipDown else { return }

        if let matchIndex = indexOfTheOneAndOnlyFaceUpCard {
            if isPair(matchIndex, index) {
                cards[matchIndex].isMatched = true
                cards[index].isMatched = true
                score += 1
            } else {
                score = max(0, score - 2)
            }
            cards[index].isFaceUp = true
        } else {
            indexOfTheOneAndOnlyFaceUpCard = index
        }
    }

    mutating func flipDownUnmatched() {
        for index in cards.indices where !cards[index].isMatched {
            cards[index].isFaceUp = false
        }
    }

    mutating func shuffle() {
        cards.shuffle()
    }

    // подсказка: одна за игру, стоит 2 очка
    mutating func hint() -> [Int] {
        guard hintsLeft > 0 else { return [] }
        let candidates = cards.indices.filter { !cards[$0].isMatched }
        for first in candidates {
            if let second = candidates.first(where: { $0 != first && isPair(first, $0) }) {
                hintsLeft -= 1
                score = max(0, score - 2)
                return [first, second]
            }
        }
        return []
    }

    private func isPair(_ first: Int, _ second: Int) -> Bool {
        if let sum = targetSum {
            return cards[first].value + cards[second].value == sum
        }
        return cards[first] == cards[second]
    }
}

extension Collection {
    var oneAndOnly: Element? {
        return count == 1 ? first : nil
    }
}
