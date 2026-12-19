import UIKit

// Оформление этого варианта игры: цвета, размеры, раскладка, подписи.
enum Palette {
    static let interfaceStyle: UIUserInterfaceStyle = .dark
    static let gameTitle = "🚀 Космическая память"

    static let background = UIColor(red: 0.043, green: 0.043, blue: 0.169, alpha: 1.0)
    static let accent = UIColor(red: 1.000, green: 0.784, blue: 0.239, alpha: 1.0)

    static let cardBack = UIColor(red: 0.247, green: 0.169, blue: 0.588, alpha: 1.0)
    static let cardBackText = UIColor.white
    static let cardBackSymbol = "✦"
    static let cardFace = UIColor(red: 0.961, green: 0.953, blue: 1.000, alpha: 1.0)
    static let cardFaceText = UIColor.black
    static let cardMatched = UIColor(white: 1.0, alpha: 0.08)
    static let cardBorder = UIColor(red: 1.000, green: 0.784, blue: 0.239, alpha: 0.6)
    static let cardBorderWidth: CGFloat = 1.0
    static let cardCornerRadius: CGFloat = 14
    static let cardFontSize: CGFloat = 26

    static let columns = 4
    static let gap: CGFloat = 10
    static let cardsTop: CGFloat = 110
    static let cardsBottomInset: CGFloat = 110
    static let controlsAtBottom = true

    static let buttonText = UIColor(red: 1.000, green: 0.784, blue: 0.239, alpha: 1.0)
    static let buttonBackground = UIColor.clear
    static let buttonCornerRadius: CGFloat = 0
    static let buttonFont: UIFont = .boldSystemFont(ofSize: 17)
    static let labelFont: UIFont = .boldSystemFont(ofSize: 20)

    static let levels = [8, 12, 16]

    static let movesTitle = "Шаги"
    static let pointsTitle = "Счёт"
    static let restartTitle = "Новая игра"
    static let mixTitle = "Перемешать"
    static let hintTitle = "Подсказка (-2)"
    static let playTitle = "Взлёт!"
}
