import UIKit

// Экран настроек: выбор темы и размера поля. Открывается кнопкой New Game.
class SettingsViewController: UIViewController {

    var onStartGame: ((Theme, Int) -> Void)?

    private let pairsOptions = [8, 12, 16]

    @IBOutlet private weak var themeControl: UISegmentedControl!
    @IBOutlet private weak var sizeControl: UISegmentedControl!

    override func viewDidLoad() {
        super.viewDidLoad()
        for control in [themeControl, sizeControl] {
            control?.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .normal)
            control?.setTitleTextAttributes([.foregroundColor: UIColor.black], for: .selected)
        }
    }

    @IBAction private func touchStart(_ sender: UIButton) {
        let theme = Theme(rawValue: themeControl.selectedSegmentIndex) ?? .space
        let pairs = pairsOptions[sizeControl.selectedSegmentIndex]
        onStartGame?(theme, pairs)
        dismiss(animated: true)
    }
}
