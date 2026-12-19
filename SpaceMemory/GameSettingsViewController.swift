import UIKit

class GameSettingsViewController: UIViewController {

    var onStartGame: ((GameTheme, Int) -> Void)?

    let titleLabel = UILabel()
    let themePicker = UISegmentedControl(items: GameTheme.allCases.map { $0.rawValue })
    let levelPicker = UISegmentedControl(items: Palette.levels.map { "\($0) пар" })
    let playButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = Palette.interfaceStyle
        view.backgroundColor = Palette.background
        setupSettingsUI()
    }

    func setupSettingsUI() {
        titleLabel.text = Palette.gameTitle
        titleLabel.font = .boldSystemFont(ofSize: 26)
        titleLabel.textColor = Palette.accent
        titleLabel.textAlignment = .center
        titleLabel.frame = CGRect(x: 20, y: 40, width: view.bounds.width - 40, height: 40)
        view.addSubview(titleLabel)

        themePicker.selectedSegmentIndex = 0
        themePicker.selectedSegmentTintColor = Palette.accent
        themePicker.setTitleTextAttributes([.foregroundColor: Palette.background], for: .selected)
        themePicker.frame = CGRect(x: 20, y: 110, width: view.bounds.width - 40, height: 40)
        view.addSubview(themePicker)

        levelPicker.selectedSegmentIndex = 0
        levelPicker.selectedSegmentTintColor = Palette.accent
        levelPicker.setTitleTextAttributes([.foregroundColor: Palette.background], for: .selected)
        levelPicker.frame = CGRect(x: 20, y: 180, width: view.bounds.width - 40, height: 40)
        view.addSubview(levelPicker)

        playButton.setTitle(Palette.playTitle, for: .normal)
        playButton.backgroundColor = Palette.accent
        playButton.setTitleColor(Palette.background, for: .normal)
        playButton.titleLabel?.font = .boldSystemFont(ofSize: 20)
        playButton.layer.cornerRadius = Palette.cardCornerRadius
        playButton.frame = CGRect(x: 20, y: 270, width: view.bounds.width - 40, height: 54)
        playButton.addTarget(self, action: #selector(startGameAction), for: .touchUpInside)
        view.addSubview(playButton)
    }

    @objc func startGameAction() {
        let selectedTheme = GameTheme.allCases[themePicker.selectedSegmentIndex]
        let selectedPairs = Palette.levels[levelPicker.selectedSegmentIndex]

        onStartGame?(selectedTheme, selectedPairs)
        dismiss(animated: true)
    }
}
