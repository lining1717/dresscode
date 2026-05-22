import Foundation

struct OutfitRecommendation: Identifiable, Codable {
    var id: UUID = UUID()
    var userId: String
    var date: Date
    var itemIDs: [UUID]
    var occasion: String
    var reason: String
    var weather: WeatherInfo
    var outfitImageURL: String?
    var isSelected: Bool = false
    var createdAt: Date = Date()
}

// MARK: - Mock Data

extension OutfitRecommendation {
    static let mockRecommendations: [OutfitRecommendation] = {
        let items = ClothingItem.mockItems
        let weather = WeatherInfo(temperature: 24, temperatureHigh: 27, temperatureLow: 20, condition: .partlyCloudy, humidity: 55, city: "上海")

        return [
            OutfitRecommendation(
                userId: "user1",
                date: Date(),
                itemIDs: [items[0].id, items[1].id],
                occasion: "日常通勤",
                reason: "简约通勤风，白衬衫+牛仔裤经典搭配，适合今日24°C天气",
                weather: weather
            ),
            OutfitRecommendation(
                userId: "user1",
                date: Date(),
                itemIDs: [items[4].id, items[1].id, items[3].id],
                occasion: "日常通勤",
                reason: "休闲舒适搭配，灰色T恤+牛仔裤外搭风衣，应对早晚温差",
                weather: weather
            ),
            OutfitRecommendation(
                userId: "user1",
                date: Date(),
                itemIDs: [items[0].id, items[2].id, items[3].id],
                occasion: "日常通勤",
                reason: "商务干练风，白衬衫+黑色西裤+卡其风衣，适合有会议的日子",
                weather: weather
            ),
        ]
    }()
}
