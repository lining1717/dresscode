import Foundation

// MARK: - 数据库直接映射模型（与 Supabase 表结构一致）

/// categories 表
struct CategoryRecord: Codable, Identifiable {
    let id: UUID
    let name: String
    let sortOrder: Int

    enum CodingKeys: String, CodingKey {
        case id, name
        case sortOrder = "sort_order"
    }
}

/// sub_categories 表
struct SubCategoryRecord: Codable, Identifiable {
    let id: UUID
    let categoryId: UUID
    let name: String
    let sortOrder: Int

    enum CodingKeys: String, CodingKey {
        case id, name
        case categoryId = "category_id"
        case sortOrder = "sort_order"
    }
}

/// clothing_items 表
struct SupabaseClothingItem: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let categoryId: UUID?
    let subCategoryId: UUID?
    let imageUrl: String?
    let thumbnailUrl: String?
    let colors: [String]
    let material: String?
    let styleTags: [String]
    let seasons: [String]
    let occasions: [String]
    let brand: String?
    let wearCount: Int
    let lastWornDate: String?
    let createdAt: String
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case categoryId = "category_id"
        case subCategoryId = "sub_category_id"
        case imageUrl = "image_url"
        case thumbnailUrl = "thumbnail_url"
        case colors, material
        case styleTags = "style_tags"
        case seasons, occasions, brand
        case wearCount = "wear_count"
        case lastWornDate = "last_worn_date"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    /// 转换为本地 ClothingItem 模型
    func toLocal(categoryName: String, subCategoryName: String) -> ClothingItem {
        let category = ClothingCategory.allCases.first { $0.rawValue == categoryName } ?? .top
        let seasonEnums = seasons.compactMap { Season(rawValue: $0) }
        let occasionEnums = occasions.compactMap { Occasion(rawValue: $0) }

        let lastWorn: Date? = lastWornDate.flatMap { ISO8601DateFormatter().date(from: $0) }
        let created: Date = ISO8601DateFormatter().date(from: createdAt) ?? Date()
        let updated: Date = ISO8601DateFormatter().date(from: updatedAt) ?? Date()

        return ClothingItem(
            id: id,
            userId: userId.uuidString,
            imageURL: imageUrl ?? "",
            thumbnailURL: thumbnailUrl,
            category: category,
            subCategory: subCategoryName,
            colors: colors,
            primaryColor: colors.first ?? "",
            material: material,
            styleTags: styleTags,
            seasons: seasonEnums,
            occasions: occasionEnums,
            brand: brand,
            customTags: [],
            purchaseDate: nil,
            wearCount: wearCount,
            lastWornDate: lastWorn,
            createdAt: created,
            updatedAt: updated,
            isActive: true
        )
    }
}

/// outfit_records 表
struct SupabaseOutfitRecord: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let clothingIds: [UUID]
    let occasion: String?
    let weather: String?
    let temperature: Double?
    let photoUrl: String?
    let notes: String?
    let wornDate: String
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case clothingIds = "clothing_ids"
        case occasion, weather, temperature
        case photoUrl = "photo_url"
        case notes
        case wornDate = "worn_date"
        case createdAt = "created_at"
    }

    /// 转换为本地 OutfitRecord 模型
    func toLocal() -> OutfitRecord {
        let worn = ISO8601DateFormatter().date(from: wornDate) ?? Date()
        let created = ISO8601DateFormatter().date(from: createdAt) ?? Date()

        var weatherInfo: WeatherInfo?
        if let temp = temperature {
            weatherInfo = WeatherInfo(
                temperature: Int(temp),
                temperatureHigh: Int(temp) + 3,
                temperatureLow: Int(temp) - 3,
                condition: weatherCondition(from: weather ?? ""),
                humidity: 50,
                city: ""
            )
        }

        return OutfitRecord(
            id: id,
            userId: userId.uuidString,
            date: worn,
            itemIDs: clothingIds,
            occasion: occasion,
            photoURL: photoUrl,
            rating: nil,
            note: notes,
            weather: weatherInfo,
            isFromRecommendation: false,
            createdAt: created
        )
    }

    private func weatherCondition(from: String) -> WeatherCondition {
        switch from {
        case "晴": return .sunny
        case "多云": return .cloudy
        case "阴": return .partlyCloudy
        case "雨": return .rainy
        case "雪": return .snowy
        case "风": return .windy
        case "雾": return .foggy
        default: return .partlyCloudy
        }
    }
}

// MARK: - 插入请求体

struct InsertClothingItem: Encodable {
    let userId: UUID
    let categoryId: UUID?
    let subCategoryId: UUID?
    let imageUrl: String?
    let colors: [String]
    let material: String?
    let styleTags: [String]
    let seasons: [String]
    let occasions: [String]
    let brand: String?

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case categoryId = "category_id"
        case subCategoryId = "sub_category_id"
        case imageUrl = "image_url"
        case colors, material
        case styleTags = "style_tags"
        case seasons, occasions, brand
    }
}

struct InsertOutfitRecord: Encodable {
    let userId: UUID
    let clothingIds: [UUID]
    let occasion: String?
    let weather: String?
    let temperature: Double?
    let notes: String?
    let wornDate: String

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case clothingIds = "clothing_ids"
        case occasion, weather, temperature, notes
        case wornDate = "worn_date"
    }
}

struct UpdateClothingWear: Encodable {
    let wearCount: Int
    let lastWornDate: String
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case wearCount = "wear_count"
        case lastWornDate = "last_worn_date"
        case updatedAt = "updated_at"
    }
}

struct UpdateClothingImageURL: Encodable {
    let imageUrl: String

    enum CodingKeys: String, CodingKey {
        case imageUrl = "image_url"
    }
}
