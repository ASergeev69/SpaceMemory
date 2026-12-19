import Foundation

enum SpaceTheme: CaseIterable {
    case cosmos
    case weather
    case digits

    var title: String {
        switch self {
        case .cosmos: return "Космос"
        case .weather: return "Погода"
        case .digits: return "Цифры (сумма 10)"
        }
    }

    var emojis: String {
        switch self {
        case .cosmos: return "🚀🌍🪐🌙⭐️☄️🛸👽🌌🔭🛰️🌞👨‍🚀🌠🌑🌎"
        case .weather: return "☀️🌧️⛈️🌈❄️🌪️🌤️☁️🌫️💨🌊🔥⚡️🌂☔️⛄️"
        case .digits: return ""
        }
    }

    var mode: Concentration.MatchMode {
        switch self {
        case .digits: return .sum(10)
        default: return .identical
        }
    }
}
