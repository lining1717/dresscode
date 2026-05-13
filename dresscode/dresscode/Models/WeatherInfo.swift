import Foundation

struct WeatherInfo: Codable {
    var temperature: Int
    var temperatureHigh: Int
    var temperatureLow: Int
    var condition: WeatherCondition
    var humidity: Int
    var city: String

    var conditionText: String {
        condition.rawValue
    }

    var weatherIcon: String {
        switch condition {
        case .sunny: return "sun.max.fill"
        case .cloudy: return "cloud.fill"
        case .partlyCloudy: return "cloud.sun.fill"
        case .rainy: return "cloud.rain.fill"
        case .snowy: return "snowflake"
        case .windy: return "wind"
        case .foggy: return "cloud.fog.fill"
        }
    }

    var summary: String {
        "\(city) \(conditionText) \(temperature)°C"
    }

    var dressingTip: String {
        if temperature >= 30 {
            return "天气炎热，建议轻薄透气穿搭"
        } else if temperature >= 25 {
            return "温暖舒适，适合简约清爽搭配"
        } else if temperature >= 20 {
            return "温度宜人，可尝试层次穿搭"
        } else if temperature >= 15 {
            return "微凉天气，建议加一件薄外套"
        } else if temperature >= 10 {
            return "偏凉，推荐毛衣或夹克"
        } else if temperature >= 5 {
            return "较冷，需要厚外套或大衣"
        } else {
            return "寒冷天气，注意保暖，推荐羽绒服"
        }
    }
}

enum WeatherCondition: String, Codable {
    case sunny = "晴"
    case cloudy = "多云"
    case partlyCloudy = "阴"
    case rainy = "雨"
    case snowy = "雪"
    case windy = "风"
    case foggy = "雾"
}
