import Foundation

/// AI 推荐单品
struct AIRecommendItem: Codable {
    let itemIDs: [String]
    let reason: String
    let score: Int
    let imageUrl: String?

    enum CodingKeys: String, CodingKey {
        case itemIDs = "itemIDs"
        case reason
        case score
        case imageUrl = "imageUrl"
    }
}

/// AI 推荐响应
struct AIRecommendResponse: Codable {
    let recommendations: [AIRecommendItem]
    let generatedAt: String?
    let message: String?
    let error: String?

    var isSuccess: Bool {
        error == nil && !recommendations.isEmpty
    }
}
