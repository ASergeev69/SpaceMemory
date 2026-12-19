import UIKit

class ViewController: UIViewController {

    private var gameEngine: Concentration!
    private var currentTheme: GameTheme = .space

    var hintTimer: Timer?

    var moves = 0 {
        didSet { movesLabel.text = "\(Palette.movesTitle): \(moves)" }
    }

    let movesLabel = UILabel()
    let pointsLabel = UILabel()
    let hintBtn = UIButton(type: .system)
    let restartBtn = UIButton(type: .system)
    let mixBtn = UIButton(type: .system)

    var cardsUI = [UIButton]()

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = Palette.interfaceStyle
        view.backgroundColor = Palette.background
        startGame(theme: .space, pairs: Palette.levels[0])
        buildInterface()
    }

    private func style(_ button: UIButton, title: String) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(Palette.buttonText, for: .normal)
        button.titleLabel?.font = Palette.buttonFont
        button.titleLabel?.adjustsFontSizeToFitWidth = true
        button.backgroundColor = Palette.buttonBackground
        button.layer.cornerRadius = Palette.buttonCornerRadius
    }

    func buildInterface() {
        style(restartBtn, title: Palette.restartTitle)
        restartBtn.addTarget(self, action: #selector(restartAction), for: .touchUpInside)

        style(mixBtn, title: Palette.mixTitle)
        mixBtn.addTarget(self, action: #selector(mixAction), for: .touchUpInside)

        style(hintBtn, title: Palette.hintTitle)
        hintBtn.addTarget(self, action: #selector(hintAction), for: .touchUpInside)

        let panel = UIStackView(arrangedSubviews: [restartBtn, mixBtn, hintBtn])
        panel.distribution = .fillEqually
        panel.spacing = 8
        panel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(panel)

        movesLabel.font = Palette.labelFont
        movesLabel.textColor = Palette.accent
        movesLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(movesLabel)

        pointsLabel.font = Palette.labelFont
        pointsLabel.textColor = Palette.accent
        pointsLabel.textAlignment = .right
        pointsLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(pointsLabel)

        let guide = view.safeAreaLayoutGuide
        var constraints: [NSLayoutConstraint] = [
            panel.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 20),
            panel.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -20),
            panel.heightAnchor.constraint(equalToConstant: 40),
            movesLabel.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 20),
            pointsLabel.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -20)
        ]
        if Palette.controlsAtBottom {
            // Кнопки снизу, счётчики сверху
            constraints += [
                panel.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -10),
                movesLabel.topAnchor.constraint(equalTo: guide.topAnchor, constant: 10),
                pointsLabel.topAnchor.constraint(equalTo: guide.topAnchor, constant: 10)
            ]
        } else {
            // Кнопки сверху, счётчики снизу
            constraints += [
                panel.topAnchor.constraint(equalTo: guide.topAnchor, constant: 10),
                movesLabel.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -10),
                pointsLabel.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -10)
            ]
        }
        NSLayoutConstraint.activate(constraints)
    }

    func startGame(theme: GameTheme, pairs: Int) {
        currentTheme = theme
        gameEngine = Concentration(numberOfPairsOfCards: pairs, theme: theme)
        moves = 0
        hintTimer?.invalidate()

        for card in cardsUI { card.removeFromSuperview() }
        cardsUI.removeAll()

        let cols = Palette.columns
        let total = pairs * 2
        let rowsCount = Int(ceil(Double(total) / Double(cols)))

        let topSpace = Palette.cardsTop
        let bottomSpace = view.bounds.height - Palette.cardsBottomInset

        let availH = bottomSpace - topSpace
        let availW = view.bounds.width - 40
        let gap = Palette.gap

        let w = (availW - (CGFloat(cols - 1) * gap)) / CGFloat(cols)
        let h = (availH - (CGFloat(rowsCount - 1) * gap)) / CGFloat(rowsCount)

        for i in 0..<total {
            let card = UIButton(type: .system)
            card.backgroundColor = Palette.cardBack
            card.setTitleColor(Palette.cardBackText, for: .normal)
            card.titleLabel?.font = .systemFont(ofSize: Palette.cardFontSize)
            card.layer.cornerRadius = Palette.cardCornerRadius
            card.layer.borderWidth = Palette.cardBorderWidth
            card.layer.borderColor = Palette.cardBorder.cgColor

            let r = i / cols
            let c = i % cols

            card.frame = CGRect(x: 20 + CGFloat(c) * (w + gap),
                                y: topSpace + CGFloat(r) * (h + gap),
                                width: w, height: h)

            card.addTarget(self, action: #selector(handleCardPress(_:)), for: .touchUpInside)
            view.addSubview(card)
            cardsUI.append(card)
        }
        refreshScreen()
    }

    @objc func handleCardPress(_ sender: UIButton) {
        guard let idx = cardsUI.firstIndex(of: sender) else { return }
        if gameEngine.cards[idx].isFaceUp || gameEngine.cards[idx].isMatched { return }

        let openCards = gameEngine.cards.filter { $0.isFaceUp && !$0.isMatched }.count
        if openCards == 2 { return }

        moves += 1
        let before = openCards
        gameEngine.chooseCard(at: idx)
        refreshScreen()

        let after = gameEngine.cards.filter { $0.isFaceUp && !$0.isMatched }.count
        if after == 2 && before == 1 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                for i in self.gameEngine.cards.indices {
                    if self.gameEngine.cards[i].isFaceUp && !self.gameEngine.cards[i].isMatched {
                        self.gameEngine.cards[i].isFaceUp = false
                    }
                }
                self.refreshScreen()
            }
        }
    }

    func refreshScreen() {
        pointsLabel.text = "\(Palette.pointsTitle): \(gameEngine.score)"
        hintBtn.isEnabled = gameEngine.hintsRemaining > 0
        hintBtn.alpha = gameEngine.hintsRemaining > 0 ? 1.0 : 0.5

        for (i, btn) in cardsUI.enumerated() {
            let card = gameEngine.cards[i]
            if card.isFaceUp || card.isMatched {
                btn.setTitle(gameEngine.text(for: card), for: .normal)
                btn.backgroundColor = card.isMatched ? Palette.cardMatched : Palette.cardFace
                btn.setTitleColor(Palette.cardFaceText, for: .normal)
            } else {
                btn.setTitle(Palette.cardBackSymbol, for: .normal)
                btn.backgroundColor = Palette.cardBack
                btn.setTitleColor(Palette.cardBackText, for: .normal)
            }
        }
    }

    @objc func restartAction() {
        let settings = GameSettingsViewController()
        settings.onStartGame = { [weak self] theme, pairs in
            self?.startGame(theme: theme, pairs: pairs)
        }
        present(settings, animated: true)
    }

    @objc func mixAction() {
        UIView.transition(with: view, duration: 0.3, options: .transitionFlipFromLeft) {
            self.gameEngine.shuffleCards()
            self.refreshScreen()
        }
    }

    @objc func hintAction() {
        let hints = gameEngine.useHint()
        guard !hints.isEmpty else { return }

        for i in hints {
            gameEngine.cards[i].isFaceUp = true
        }
        refreshScreen()

        hintTimer?.invalidate()
        hintTimer = Timer.scheduledTimer(withTimeInterval: 2.5, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            for i in hints {
                if !self.gameEngine.cards[i].isMatched {
                    self.gameEngine.cards[i].isFaceUp = false
                }
            }
            self.refreshScreen()
        }
    }
}
