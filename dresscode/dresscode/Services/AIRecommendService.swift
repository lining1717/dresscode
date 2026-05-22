import Foundation
import Auth

/// AI 穿搭推荐服务 — 调用 Supabase Edge Function
@MainActor
final class AIRecommendService {
    static let shared = AIRecommendService()

    private var edgeFunctionURL: String {
        "\(Config.supabaseURL.absoluteString)/functions/v1/ai-recommend"
    }

    private var outfitImageURL: String {
        "\(Config.supabaseURL.absoluteString)/functions/v1/ai-outfit-image"
    }

    private init() {}

    /// 生成 AI 穿搭推荐
    /// - Parameters:
    ///   - userId: 当前用户 UUID 字符串
    ///   - occasion: 场景（如"日常通勤"）
    ///   - weather: 天气摘要
    ///   - temperature: 温度
    ///   - humidity: 湿度
    ///   - city: 城市
    ///   - count: 推荐数量，默认 3
    /// - Returns: AI 推荐列表，失败时返回空数组
    func generateRecommendations(
        userId: String,
        occasion: String,
        weather: String,
        temperature: Int,
        humidity: Int,
        city: String,
        count: Int = 3
    ) async throws -> [AIRecommendItem] {
        let body: [String: Any] = [
            "userId": userId,
            "occasion": occasion,
            "weather": [
                "temperature": temperature,
                "condition": weather,
                "humidity": humidity,
                "city": city,
            ],
            "count": count,
        ]

        let jsonData = try JSONSerialization.data(withJSONObject: body)

        var request = URLRequest(url: URL(string: edgeFunctionURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(Config.supabaseKey, forHTTPHeaderField: "apikey")
        // 传递用户的 Bearer token 以通过 Edge Function 的 auth 校验
        if let session = AuthService.shared.session {
            request.setValue(
                "Bearer \(session.accessToken)",
                forHTTPHeaderField: "Authorization"
            )
        }
        request.httpBody = jsonData
        request.timeoutInterval = 60

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIRecommendError.invalidResponse
        }

        if httpResponse.statusCode != 200 {
            let errorBody = String(data: data, encoding: .utf8) ?? ""
            throw AIRecommendError.httpError(statusCode: httpResponse.statusCode, body: errorBody)
        }

        let decoder = JSONDecoder()
        let result = try decoder.decode(AIRecommendResponse.self, from: data)

        if let error = result.error {
            throw AIRecommendError.serverError(error)
        }

        return result.recommendations
    }

    /// 调用 ai-outfit-image Edge Function 生成穿搭效果图
    /// - Returns: 生成的图片 URL，失败返回 nil
    func generateOutfitImage(
        items: [ClothingItem],
        occasion: String
    ) async -> String? {
        let outfitItems = items.map { item in
            [
                "category": item.category.rawValue,
                "subCategory": item.subCategory ?? item.displayName,
                "color": item.primaryColor,
                "material": item.material as Any,
                "style": item.styleTags.first as Any,
            ] as [String: Any]
        }

        let body: [String: Any] = [
            "items": outfitItems,
            "occasion": occasion,
        ]

        guard let jsonData = try? JSONSerialization.data(withJSONObject: body) else {
            return nil
        }

        var request = URLRequest(url: URL(string: outfitImageURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(Config.supabaseKey, forHTTPHeaderField: "apikey")
        if let session = AuthService.shared.session {
            request.setValue(
                "Bearer \(session.accessToken)",
                forHTTPHeaderField: "Authorization"
            )
        }
        request.httpBody = jsonData
        request.timeoutInterval = 120

        guard let (data, response) = try? await URLSession.shared.data(for: request),
              let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            return nil
        }

        struct ImageResult: Codable {
            let imageUrl: String
        }

        if let result = try? JSONDecoder().decode(ImageResult.self, from: data) {
            return result.imageUrl
        }
        return nil
    }
}

// MARK: - Error Types

enum AIRecommendError: LocalizedError {
    case invalidResponse
    case httpError(statusCode: Int, body: String)
    case serverError(String)
    case notEnoughItems

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "服务器响应无效"
        case .httpError(let code, let body):
            return "请求失败 (\(code)): \(body)"
        case .serverError(let msg):
            return msg
        case .notEnoughItems:
            return "衣柜衣物不足，请至少添加3件衣物"
        }
    }
}
