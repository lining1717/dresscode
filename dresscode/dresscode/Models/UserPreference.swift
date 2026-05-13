import Foundation

struct UserPreference: Codable {
    var userId: String
    var preferredStyles: [String]
    var dislikedStyles: [String]
    var defaultOccasion: String
    var morningPushTime: String?
    var colorPreferences: [String]
    var styleProfile: [String: Double]
    var onboardingCompleted: Bool
    var createdAt: Date
    var updatedAt: Date

    static let `default` = UserPreference(
        userId: "user1",
        preferredStyles: ["简约", "商务"],
        dislikedStyles: [],
        defaultOccasion: "日常通勤",
        morningPushTime: "08:00",
        colorPreferences: ["白色", "黑色", "蓝色"],
        styleProfile: [:],
        onboardingCompleted: false,
        createdAt: Date(),
        updatedAt: Date()
    )
}
