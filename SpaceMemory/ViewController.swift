import UIKit

class ViewController: UIViewController {

    // MARK: - Model

    private lazy var game = Concentration(numberOfPairsOfCards: numberOfPairsOfCards)

    // MARK: - Computed Properties

    var numberOfPairsOfCards: Int {
        get {
            return (cardButtons.count + 1) / 2
        }
    }

    // MARK: - Properties

    private(set) var flipCount = 0 {
        didSet {
            updateFlipCountLabel()
        }
    }

    // MARK: - Outlets

    @IBOutlet private weak var flipCountLabel: UILabel! {
        didSet {
            updateFlipCountLabel()
        }
    }

    @IBOutlet private weak var scoreLabel: UILabel!

    @IBOutlet private var cardButtons: [UIButton]!

    // MARK: - Actions

    @IBAction private func touchCard(_ sender: UIButton) {
        flipCount += 1
        if let cardNumber = cardButtons.firstIndex(of: sender) {
            game.chooseCard(at: cardNumber)
            updateViewFromModel()
        } else {
            print("choosen card was not in cardButtons")
        }
    }

    @IBAction private func touchNewGame(_ sender: UIButton) {
        game = Concentration(numberOfPairsOfCards: numberOfPairsOfCards)
        flipCount = 0
        emojiChoices = themes[themes.count.arc4random]
        emoji = [Card: String]()
        updateViewFromModel()
    }

    @IBAction private func touchShuffle(_ sender: UIButton) {
        game.shuffle()
        updateViewFromModel()
    }

    @IBAction private func touchHint(_ sender: UIButton) {
        let hintIndices = game.hint()
        for index in hintIndices {
            let button = cardButtons[index]
            button.setTitle(emoji(for: game.cards[index]), for: UIControl.State.normal)
            button.backgroundColor = UIColor.white
        }
        scoreLabel.text = "Score: \(game.score)"
        // через секунду возвращаем экран к состоянию модели
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            self?.updateViewFromModel()
        }
    }

    // MARK: - View Update

    private func updateViewFromModel() {
        scoreLabel.text = "Score: \(game.score)"
        for index in cardButtons.indices {
            let button = cardButtons[index]
            let card = game.cards[index]
            if card.isFaceUp {
                button.setTitle(emoji(for: card), for: UIControl.State.normal)
                button.backgroundColor = UIColor.white
            } else {
                button.setTitle("", for: UIControl.State.normal)
                button.backgroundColor = card.isMatched ? UIColor.clear : UIColor.purple
            }
        }
    }

    private func updateFlipCountLabel() {
        let attributes: [NSAttributedString.Key: Any] = [
            .strokeWidth: 5.0,
            .strokeColor: UIColor.yellow
        ]
        let attributedString = NSAttributedString(string: "Flips: \(flipCount)", attributes: attributes)
        flipCountLabel.attributedText = attributedString
    }

    // MARK: - Emoji

    private func emoji(for card: Card) -> String {
        if emoji[card] == nil, emojiChoices.count > 0 {
            let randomStringIndex = emojiChoices.index(emojiChoices.startIndex,
                                                       offsetBy: emojiChoices.count.arc4random)
            emoji[card] = String(emojiChoices.remove(at: randomStringIndex))
        }
        return emoji[card] ?? "?"
    }

    // темы карт: при каждой новой игре выбирается случайная
    private let themes = ["🚀🌍🪐🌙⭐️☄️🛸👽", "☀️🌧️⛈️🌈❄️🌪️☁️⚡️", "🐶🐱🐭🐹🐰🦊🐻🐼"]
    private lazy var emojiChoices = themes[0]
    private var emoji = [Card: String]()
}

// MARK: - Extensions

extension Int {
    var arc4random: Int {
        if self > 0 {
            return Int(arc4random_uniform(UInt32(self)))
        } else if self < 0 {
            return -Int(arc4random_uniform(UInt32(abs(self))))
        } else {
            return 0
        }
    }
}
