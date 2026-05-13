import Foundation

struct OutfitRecord: Identifiable, Codable {
    var id: UUID = UUID()
    var userId: String
    var date: Date
    var itemIDs: [UUID]
    var occasion: String?
    var photoURL: String?
    var rating: Int?
    var note: String?
    var weather: WeatherInfo?
    var isFromRecommendation: Bool = false
    var createdAt: Date = Date()

    var ratingStars: String {
        guard let rating = rating else { return "" }
        return String(repeating: "⭐", count: rating)
    }
}

// MARK: - Mock Data

extension OutfitRecord {
    static let mockRecords: [OutfitRecord] = {
        let items = ClothingItem.mockItems
        let today = Date()
        let calendar = Calendar.current

        return [
            OutfitRecord(
                userId: "user1",
                date: today,
                itemIDs: [items[0].id, items[1].id],
                occasion: "日常通勤",
                rating: 4,
                weather: WeatherInfo(temperature: 24, temperatureHigh: 27, temperatureLow: 20, condition: .partlyCloudy, humidity: 55, city: "上海"),
                isFromRecommendation: true
            ),
            OutfitRecord(
                userId: "user1",
                date: calendar.date(byAdding: .day, value: -1, to: today)!,
                itemIDs: [items[4].id, items[1].id],
                occasion: "休闲周末",
                rating: 5,
                weather: WeatherInfo(temperature: 26, temperatureHigh: 29, temperatureLow: 22, condition: .sunny, humidity: 50, city: "上海"),
                isFromRecommendation: false
            ),
            OutfitRecord(
                userId: "user1",
                date: calendar.date(byAdding: .day, value: -2, to: today)!,
                itemIDs: [items[0].id, items[2].id, items[3].id],
                occasion: "正式会议",
                rating: 4,
                weather: WeatherInfo(temperature: 22, temperatureHigh: 25, temperatureLow: 18, condition: .cloudy, humidity: 60, city: "上海"),
                isFromRecommendation: true
            ),
            OutfitRecord(
                userId: "user1",
                date: calendar.date(byAdding: .day, value: -5, to: today)!,
                itemIDs: [items[5].id],
                occasion: "约会",
                rating: 5,
                weather: WeatherInfo(temperature: 28, temperatureHigh: 31, temperatureLow: 24, condition: .sunny, humidity: 45, city: "上海"),
                isFromRecommendation: false
            ),
        ]
    }()
}
