import UIKit

// Контроллер (MVC: Controller): показывает модель Concentration на экране.
final class GameViewController: UIViewController {

    private var theme: SpaceTheme = .cosmos
    private var numberOfPairs = 8
    private lazy var game = Concentration(numberOfPairsOfCards: numberOfPairs, mode: theme.mode)

    private var emojiChoices = ""
    private var emoji = [Card: String]()

    private let header = UIStackView()
    private let gridStack = UIStackView()
    private let toolbar = UIStackView()
    private let titleLabel = UILabel()
    private let scoreLabel = UILabel()
    private let flipsLabel = UILabel()
    private let timeLabel = UILabel()
    private var hintButton: UIButton?
    private var cardViews = [CardView]()

    private var timer: Timer?
    private var seconds = 0 {
        didSet { timeLabel.text = String(format: "⏱ %02d:%02d", seconds / 60, seconds % 60) }
    }

    private var columns: Int {
        return numberOfPairs <= 6 ? 3 : 4
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = SpaceColors.background
        buildHeader()
        buildToolbar()
        buildGrid()
        newGame()
    }

    // MARK: - Интерфейс (Stack View + Auto Layout, лекции 4 и 6)

    private func buildHeader() {
        titleLabel.text = "КОСМИЧЕСКАЯ ПАМЯТЬ"
        titleLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        titleLabel.textColor = SpaceColors.gold
        titleLabel.textAlignment = .center

        scoreLabel.font = .monospacedDigitSystemFont(ofSize: 44, weight: .heavy)
        scoreLabel.textColor = .white
        scoreLabel.textAlignment = .center

        let side: [UILabel] = [flipsLabel, timeLabel]
        for label in side {
            label.font = .monospacedDigitSystemFont(ofSize: 15, weight: .medium)
            label.textColor = SpaceColors.muted
        }
        flipsLabel.textAlignment = .left
        timeLabel.textAlignment = .right

        let row = UIStackView(arrangedSubviews: [flipsLabel, scoreLabel, timeLabel])
        row.axis = .horizontal
        row.distribution = .fillEqually
        row.alignment = .center

        header.axis = .vertical
        header.spacing = 2
        header.addArrangedSubview(titleLabel)
        header.addArrangedSubview(row)
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: guide.topAnchor, constant: 8),
            header.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            header.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16)
        ])
    }

    private func buildToolbar() {
        let items: [(icon: String, title: String, action: Selector)] = [
            ("sparkles", "Тема", #selector(chooseTheme)),
            ("square.grid.3x3", "Поле", #selector(chooseSize)),
            ("shuffle", "Смешать", #selector(shuffleCards)),
            ("lightbulb", "Подсказка", #selector(showHint))
        ]
        for item in items {
            var config = UIButton.Configuration.plain()
            config.image = UIImage(systemName: item.icon)
            config.title = item.title
            config.imagePlacement = .top
            config.imagePadding = 4
            config.baseForegroundColor = SpaceColors.gold
            config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
                var outgoing = incoming
                outgoing.font = UIFont.systemFont(ofSize: 11, weight: .medium)
                return outgoing
            }
            let button = UIButton(configuration: config)
            button.addTarget(self, action: item.action, for: .touchUpInside)
            toolbar.addArrangedSubview(button)
            if item.action == #selector(showHint) {
                hintButton = button
            }
        }
        toolbar.axis = .horizontal
        toolbar.distribution = .fillEqually
        toolbar.backgroundColor = SpaceColors.panel
        toolbar.layer.cornerRadius = 22
        toolbar.isLayoutMarginsRelativeArrangement = true
        toolbar.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 6, leading: 6, bottom: 6, trailing: 6)
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(toolbar)

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            toolbar.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -8),
            toolbar.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            toolbar.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
            toolbar.heightAnchor.constraint(equalToConstant: 64)
        ])
    }

    private func buildGrid() {
        gridStack.axis = .vertical
        gridStack.distribution = .fillEqually
        gridStack.spacing = 8
        gridStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gridStack)

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            gridStack.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 16),
            gridStack.bottomAnchor.constraint(equalTo: toolbar.topAnchor, constant: -16),
            gridStack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            gridStack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16)
        ])
    }

    private func rebuildCardViews() {
        gridStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        cardViews.removeAll()

        var row: UIStackView?
        for index in game.cards.indices {
            if index % columns == 0 {
                let newRow = UIStackView()
                newRow.axis = .horizontal
                newRow.distribution = .fillEqually
                newRow.spacing = 8
                gridStack.addArrangedSubview(newRow)
                row = newRow
            }
            let cardView = CardView()
            cardView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(touchCard(_:))))
            row?.addArrangedSubview(cardView)
            cardViews.append(cardView)
        }
        // добиваем последний ряд пустыми view, чтобы все карты были одного размера
        while let lastRow = row, lastRow.arrangedSubviews.count < columns {
            lastRow.addArrangedSubview(UIView())
        }
    }

    // MARK: - Игра

    private func newGame() {
        game = Concentration(numberOfPairsOfCards: numberOfPairs, mode: theme.mode)
        emojiChoices = theme.emojis
        emoji = [:]
        rebuildCardViews()

        seconds = 0
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.seconds += 1
        }
        updateViewFromModel(animated: false)
    }

    @objc private func touchCard(_ recognizer: UITapGestureRecognizer) {
        guard let cardView = recognizer.view as? CardView,
              let index = cardViews.firstIndex(of: cardView) else { return }
        game.chooseCard(at: index)
        updateViewFromModel(animated: true)
        if game.isFinished {
            finishGame()
        }
    }

    private func updateViewFromModel(animated: Bool) {
        scoreLabel.text = "\(game.score)"
        flipsLabel.text = "↻ \(game.flipCount)"
        hintButton?.isEnabled = game.hintsLeft > 0

        for index in cardViews.indices {
            let card = game.cards[index]
            let cardView = cardViews[index]
            cardView.symbol = emoji(for: card)

            if cardView.isFaceUp != card.isFaceUp {
                if animated {
                    UIView.transition(with: cardView, duration: 0.35, options: .transitionFlipFromLeft) {
                        cardView.isFaceUp = card.isFaceUp
                    }
                } else {
                    cardView.isFaceUp = card.isFaceUp
                }
            }

            // найденная пара исчезает, как только её перевернули обратно
            let shouldHide = card.isMatched && !card.isFaceUp
            let targetAlpha: CGFloat = shouldHide ? 0 : 1
            if cardView.alpha != targetAlpha {
                let changes = {
                    cardView.alpha = targetAlpha
                    cardView.transform = shouldHide ? CGAffineTransform(scaleX: 0.2, y: 0.2) : .identity
                }
                if animated {
                    UIView.animate(withDuration: 0.6, delay: 0.3, options: [], animations: changes)
                } else {
                    changes()
                }
            }
            cardView.isUserInteractionEnabled = !shouldHide
        }
    }

    private func emoji(for card: Card) -> String {
        if case .sum = game.mode {
            return "\(card.value)"
        }
        if emoji[card] == nil, emojiChoices.count > 0 {
            let randomIndex = emojiChoices.index(emojiChoices.startIndex, offsetBy: emojiChoices.count.arc4random)
            emoji[card] = String(emojiChoices.remove(at: randomIndex))
        }
        return emoji[card] ?? "?"
    }

    private func finishGame() {
        timer?.invalidate()
        let message = "Очки: \(game.score)\nПереворотов: \(game.flipCount)\nВремя: \(String(format: "%02d:%02d", seconds / 60, seconds % 60))"
        let alert = UIAlertController(title: "Миссия выполнена! 🚀", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Ещё полёт", style: .default) { [weak self] _ in
            self?.newGame()
        })
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            self?.present(alert, animated: true)
        }
    }

    // MARK: - Кнопки нижней панели

    @objc private func chooseTheme() {
        let sheet = UIAlertController(title: "Новая игра", message: "Выбери тему карт", preferredStyle: .actionSheet)
        for theme in SpaceTheme.allCases {
            sheet.addAction(UIAlertAction(title: theme.title, style: .default) { [weak self] _ in
                self?.theme = theme
                self?.newGame()
            })
        }
        sheet.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        presentSheet(sheet)
    }

    @objc private func chooseSize() {
        let sheet = UIAlertController(title: "Размер поля", message: nil, preferredStyle: .actionSheet)
        for pairs in [6, 8, 10, 12] {
            sheet.addAction(UIAlertAction(title: "\(pairs) пар", style: .default) { [weak self] _ in
                self?.numberOfPairs = pairs
                self?.newGame()
            })
        }
        sheet.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        presentSheet(sheet)
    }

    private func presentSheet(_ sheet: UIAlertController) {
        // на iPad action sheet показывается как popover и ему нужна точка привязки
        sheet.popoverPresentationController?.sourceView = toolbar
        sheet.popoverPresentationController?.sourceRect = toolbar.bounds
        present(sheet, animated: true)
    }

    @objc private func shuffleCards() {
        game.shuffle()
        UIView.transition(with: gridStack, duration: 0.5, options: .transitionCrossDissolve) {
            self.updateViewFromModel(animated: false)
        }
    }

    @objc private func showHint() {
        guard let pair = game.hint() else { return }
        updateViewFromModel(animated: false)
        cardViews[pair.0].isHinted = true
        cardViews[pair.1].isHinted = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.cardViews.forEach { $0.isHinted = false }
        }
    }
}
