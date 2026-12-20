import UIKit

class ViewController: UIViewController {

    // MARK: - Model

    private var theme = Theme.space
    private var numberOfPairsOfCards = 8
    private lazy var game = Concentration(numberOfPairsOfCards: numberOfPairsOfCards, targetSum: theme.targetSum)

    // MARK: - Properties

    private(set) var flipCount = 0 {
        didSet {
            updateFlipCountLabel()
        }
    }

    private var cardButtons = [UIButton]()
    private let cardBackColor = UIColor.purple
    private let cardFaceColor = UIColor.white

    // MARK: - Outlets

    @IBOutlet private weak var flipCountLabel: UILabel! {
        didSet {
            updateFlipCountLabel()
        }
    }

    @IBOutlet private weak var scoreLabel: UILabel!
    @IBOutlet private weak var hintButton: UIButton!
    @IBOutlet private weak var cardsStackView: UIStackView!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        startNewGame()
    }

    // MARK: - Actions

    @IBAction private func touchCard(_ sender: UIButton) {
        guard let cardNumber = cardButtons.firstIndex(of: sender) else {
            print("choosen card was not in cardButtons")
            return
        }
        let card = game.cards[cardNumber]
        guard !card.isFaceUp, !card.isMatched, !game.isWaitingForFlipDown else { return }

        flipCount += 1
        game.chooseCard(at: cardNumber)
        updateViewFromModel()

        if game.isWaitingForFlipDown {
            // две разные карты: показываем их полторы секунды и закрываем
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                self?.game.flipDownUnmatched()
                self?.updateViewFromModel()
            }
        } else if game.isFinished {
            showWinAlert()
        }
    }

    @IBAction private func touchNewGame(_ sender: UIButton) {
        guard let settings = storyboard?.instantiateViewController(withIdentifier: "Settings") as? SettingsViewController else { return }
        settings.onStartGame = { [weak self] theme, pairs in
            self?.theme = theme
            self?.numberOfPairsOfCards = pairs
            self?.startNewGame()
        }
        present(settings, animated: true)
    }

    @IBAction private func touchShuffle(_ sender: UIButton) {
        UIView.transition(with: cardsStackView, duration: 0.3, options: .transitionFlipFromLeft) {
            self.game.shuffle()
            self.updateViewFromModel()
        }
    }

    @IBAction private func touchHint(_ sender: UIButton) {
        let hintIndices = game.hint()
        for index in hintIndices {
            let button = cardButtons[index]
            button.setTitle(emoji(for: game.cards[index]), for: UIControl.State.normal)
            button.backgroundColor = cardFaceColor
        }
        scoreLabel.text = "Score: \(game.score)"
        hintButton.isEnabled = game.hintsLeft > 0
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.updateViewFromModel()
        }
    }

    // MARK: - Game

    private func startNewGame() {
        game = Concentration(numberOfPairsOfCards: numberOfPairsOfCards, targetSum: theme.targetSum)
        flipCount = 0
        emojiChoices = theme.emoji
        emoji = [Card: String]()
        createCardButtons()
        updateViewFromModel()
    }

    // карты создаются кодом, потому что их число выбирается в настройках
    private func createCardButtons() {
        cardsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        cardButtons.removeAll()

        let columns = 4
        let rows = (game.cards.count + columns - 1) / columns
        for _ in 0..<rows {
            let rowStackView = UIStackView()
            rowStackView.axis = .horizontal
            rowStackView.distribution = .fillEqually
            rowStackView.spacing = cardsStackView.spacing
            for _ in 0..<columns {
                let button = UIButton(type: .system)
                button.backgroundColor = cardBackColor
                button.layer.cornerRadius = 14
                button.titleLabel?.font = UIFont.systemFont(ofSize: numberOfPairsOfCards > 12 ? 30 : 40)
                button.setTitleColor(UIColor.black, for: UIControl.State.normal)
                button.addTarget(self, action: #selector(touchCard(_:)), for: .touchUpInside)
                rowStackView.addArrangedSubview(button)
                cardButtons.append(button)
            }
            cardsStackView.addArrangedSubview(rowStackView)
        }
    }

    private func showWinAlert() {
        let alert = UIAlertController(title: "Победа! 🚀",
                                      message: "Ходов: \(flipCount)\nОчки: \(game.score)",
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Ещё раз", style: .default) { [weak self] _ in
            self?.startNewGame()
        })
        present(alert, animated: true)
    }

    // MARK: - View Update

    private func updateViewFromModel() {
        scoreLabel.text = "Score: \(game.score)"
        hintButton.isEnabled = game.hintsLeft > 0
        hintButton.alpha = game.hintsLeft > 0 ? 1.0 : 0.5

        for index in cardButtons.indices {
            let button = cardButtons[index]
            let card = game.cards[index]
            if card.isFaceUp || card.isMatched {
                button.setTitle(emoji(for: card), for: UIControl.State.normal)
                button.backgroundColor = card.isMatched ? UIColor.clear : cardFaceColor
                button.setTitleColor(card.isMatched ? UIColor.white : UIColor.black, for: UIControl.State.normal)
            } else {
                button.setTitle("", for: UIControl.State.normal)
                button.backgroundColor = cardBackColor
            }
        }
    }

    private func updateFlipCountLabel() {
        let attributes: [NSAttributedString.Key: Any] = [
            .strokeWidth: 5.0,
            .strokeColor: UIColor.yellow
        ]
        let attributedString = NSAttributedString(string: "Flips: \(flipCount)", attributes: attributes)
        flipCountLabel?.attributedText = attributedString
    }

    // MARK: - Emoji

    private func emoji(for card: Card) -> String {
        if theme.targetSum != nil {
            return "\(card.value)"
        }
        if emoji[card] == nil, emojiChoices.count > 0 {
            let randomStringIndex = emojiChoices.index(emojiChoices.startIndex,
                                                       offsetBy: emojiChoices.count.arc4random)
            emoji[card] = String(emojiChoices.remove(at: randomStringIndex))
        }
        return emoji[card] ?? "?"
    }

    private var emojiChoices = ""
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
