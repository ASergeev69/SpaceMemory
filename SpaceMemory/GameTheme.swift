import Foundation

enum GameTheme: String, CaseIterable {
    case space = "Космос"
    case weather = "Погода"
    case numbers = "Цифры"

    // В теме с числами парой считаются две карты с такой суммой
    static let targetSum = 10

    var emojis: [String] {
        switch self {
        case .space: return "🚀🌍🪐🌙⭐️☄️🛸👽🌌🔭🛰️🌞👨‍🚀🌠🌑🌎".map { String($0) }
        case .weather: return "☀️🌧️⛈️🌈❄️🌪️🌤️☁️🌫️💨🌊🔥⚡️🌂☔️⛄️".map { String($0) }
        case .numbers: return []
        }
    }
}
