import Foundation

struct ClothingItem: Identifiable, Codable {
    var id: UUID = UUID()
    var userId: String
    var imageURL: String
    var thumbnailURL: String?
    var category: ClothingCategory
    var subCategory: String
    var colors: [String]
    var primaryColor: String
    var material: String?
    var styleTags: [String]
    var seasons: [Season]
    var occasions: [Occasion]
    var brand: String?
    var customTags: [String] = []
    var purchaseDate: Date?
    var wearCount: Int = 0
    var lastWornDate: Date?
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var isActive: Bool = true

    var displayName: String {
        "\(primaryColor)\(subCategory)"
    }

    var seasonText: String {
        seasons.map(\.rawValue).joined(separator: "·")
    }

    var occasionText: String {
        occasions.map(\.rawValue).joined(separator: "·")
    }

    var styleText: String {
        styleTags.joined(separator: "·")
    }

    var wearStatus: String {
        if wearCount == 0 { return "从未穿着" }
        return "已穿\(wearCount)次"
    }
}

// MARK: - Enums

enum ClothingCategory: String, Codable, CaseIterable {
    case top = "上衣"
    case bottom = "下装"
    case dress = "裙装"
    case outerwear = "外套"
    case jumpsuit = "连体"
    case shoes = "鞋"
    case bag = "包"
    case accessory = "配饰"

    var icon: String {
        switch self {
        case .top: return "tshirt.fill"
        case .bottom: return "figure.walk"
        case .dress: return "person.fill"
        case .outerwear: return "coat.fill"
        case .jumpsuit: return "figure.stand"
        case .shoes: return "shoe.fill"
        case .bag: return "bag.fill"
        case .accessory: return "sparkles"
        }
    }
}

enum Season: String, Codable, CaseIterable {
    case spring = "春"
    case summer = "夏"
    case autumn = "秋"
    case winter = "冬"
    case allSeason = "四季"
}

enum Occasion: String, Codable, CaseIterable {
    case commute = "日常通勤"
    case meeting = "正式会议"
    case clientVisit = "客户拜访"
    case casual = "休闲周末"
    case date = "约会"
    case sport = "运动"
}

// MARK: - Mock Data

extension ClothingItem {
    static let mockItems: [ClothingItem] = [
        ClothingItem(
            userId: "user1",
            imageURL: "",
            category: .top,
            subCategory: "白衬衫",
            colors: ["白色"],
            primaryColor: "白色",
            material: "棉",
            styleTags: ["简约", "商务"],
            seasons: [.spring, .summer, .autumn],
            occasions: [.commute, .meeting],
            customTags: []
        ),
        ClothingItem(
            userId: "user1",
            imageURL: "",
            category: .bottom,
            subCategory: "牛仔裤",
            colors: ["蓝色"],
            primaryColor: "蓝色",
            material: "牛仔",
            styleTags: ["休闲", "简约"],
            seasons: [.spring, .autumn, .winter],
            occasions: [.casual, .commute],
            customTags: [],
            wearCount: 5
        ),
        ClothingItem(
            userId: "user1",
            imageURL: "",
            category: .bottom,
            subCategory: "黑色西裤",
            colors: ["黑色"],
            primaryColor: "黑色",
            material: "化纤",
            styleTags: ["商务", "简约"],
            seasons: [.spring, .autumn, .winter],
            occasions: [.meeting, .clientVisit],
            customTags: []
        ),
        ClothingItem(
            userId: "user1",
            imageURL: "",
            category: .outerwear,
            subCategory: "风衣",
            colors: ["卡其色"],
            primaryColor: "卡其色",
            material: "棉",
            styleTags: ["商务", "休闲"],
            seasons: [.spring, .autumn],
            occasions: [.commute, .meeting, .date],
            customTags: [],
            wearCount: 3
        ),
        ClothingItem(
            userId: "user1",
            imageURL: "",
            category: .top,
            subCategory: "T恤",
            colors: ["灰色"],
            primaryColor: "灰色",
            material: "棉",
            styleTags: ["休闲", "简约"],
            seasons: [.summer],
            occasions: [.casual, .sport],
            customTags: [],
            wearCount: 8
        ),
        ClothingItem(
            userId: "user1",
            imageURL: "",
            category: .dress,
            subCategory: "连衣裙",
            colors: ["红色"],
            primaryColor: "红色",
            material: "丝",
            styleTags: ["优雅", "甜美"],
            seasons: [.summer],
            occasions: [.date, .casual],
            customTags: [],
            wearCount: 2
        ),
        ClothingItem(
            userId: "user1",
            imageURL: "",
            category: .top,
            subCategory: "卫衣",
            colors: ["黑色"],
            primaryColor: "黑色",
            material: "棉",
            styleTags: ["休闲", "运动"],
            seasons: [.autumn, .winter],
            occasions: [.casual, .sport],
            customTags: []
        ),
        ClothingItem(
            userId: "user1",
            imageURL: "",
            category: .bottom,
            subCategory: "半身裙",
            colors: ["米色"],
            primaryColor: "米色",
            material: "棉",
            styleTags: ["甜美", "休闲"],
            seasons: [.spring, .summer],
            occasions: [.casual, .date],
            customTags: [],
            wearCount: 4
        ),
    ]
}
