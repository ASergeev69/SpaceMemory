import Foundation

enum Theme: Int, CaseIterable {
    case space
    case weather
    case numbers

    var title: String {
        switch self {
        case .space: return "Космос"
        case .weather: return "Погода"
        case .numbers: return "Цифры"
        }
    }

    var emoji: String {
        switch self {
        case .space: return "🚀🌍🪐🌙⭐️☄️🛸👽🌌🔭🛰️🌞👨‍🚀🌠🌑🌎"
        case .weather: return "☀️🌧️⛈️🌈❄️🌪️🌤️☁️🌫️💨🌊🔥⚡️🌂☔️⛄️"
        case .numbers: return ""
        }
    }

    // в теме «Цифры» парой считаются две карты с суммой 10
    var targetSum: Int? {
        return self == .numbers ? 10 : nil
    }
}
