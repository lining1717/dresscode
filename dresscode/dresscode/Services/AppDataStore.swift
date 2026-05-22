import Combine
import Foundation
import SwiftUI

/// 核心数据管理器 — 管理所有衣柜数据、穿搭记录、推荐和用户偏好
/// 本地缓存 + Supabase 同步
@MainActor
final class AppDataStore: ObservableObject {
    static let shared = AppDataStore()

    private let service = SupabaseService.shared

    // MARK: - Published Properties

    @Published var wardrobeItems: [ClothingItem] = []
    @Published var outfitRecords: [OutfitRecord] = []
    @Published var recommendations: [OutfitRecommendation] = []
    @Published var userPreference: UserPreference = .default
    @Published var currentWeather: WeatherInfo = WeatherInfo(
        temperature: 24, temperatureHigh: 27, temperatureLow: 20,
        condition: .partlyCloudy, humidity: 55, city: "上海"
    )
    @Published var isLoading: Bool = false
    @Published var isGeneratingAI: Bool = false
    @Published var errorMessage: String?

    /// 分类缓存（从 Supabase 加载）
    @Published var categories: [CategoryRecord] = []
    @Published var subCategories: [UUID: [SubCategoryRecord]] = [:]

    // MARK: - Computed

    var totalItems: Int { wardrobeItems.count }

    var activeItems: [ClothingItem] {
        wardrobeItems.filter(\.isActive)
    }

    var recentRecords: [OutfitRecord] {
        Array(outfitRecords.prefix(10))
    }

    var todayRecord: OutfitRecord? {
        outfitRecords.first { Calendar.current.isDateInToday($0.date) }
    }

    var todayRecommendations: [OutfitRecommendation] {
        recommendations.filter { Calendar.current.isDateInToday($0.date) }
    }

    var wardrobeUtilization: Double {
        let recent30Days = Calendar.current.date(byAdding: .day, value: -30, to: Date())!
        let wornIDs = Set(outfitRecords.filter { $0.date >= recent30Days }.flatMap(\.itemIDs))
        let total = activeItems.count
        guard total > 0 else { return 0 }
        return Double(wornIDs.count) / Double(total)
    }

    // MARK: - Item Lookup

    func items(for ids: [UUID]) -> [ClothingItem] {
        wardrobeItems.filter { ids.contains($0.id) }
    }

    func item(id: UUID) -> ClothingItem? {
        wardrobeItems.first { $0.id == id }
    }

    // MARK: - Category Counts

    func count(for category: ClothingCategory) -> Int {
        activeItems.filter { $0.category == category }.count
    }

    var categoryCounts: [(ClothingCategory, Int)] {
        ClothingCategory.allCases.map { ($0, count(for: $0)) }
    }

    // MARK: - Filter

    func filteredItems(
        category: ClothingCategory? = nil,
        season: Season? = nil,
        occasion: Occasion? = nil,
        color: String? = nil,
        searchText: String = ""
    ) -> [ClothingItem] {
        var items = activeItems

        if let category = category {
            items = items.filter { $0.category == category }
        }
        if let season = season {
            items = items.filter { $0.seasons.contains(season) }
        }
        if let occasion = occasion {
            items = items.filter { $0.occasions.contains(occasion) }
        }
        if let color = color {
            items = items.filter { $0.primaryColor == color }
        }
        if !searchText.isEmpty {
            items = items.filter {
                $0.subCategory.localizedCaseInsensitiveContains(searchText) ||
                $0.primaryColor.localizedCaseInsensitiveContains(searchText) ||
                $0.styleTags.joined().localizedCaseInsensitiveContains(searchText)
            }
        }
        return items
    }

    // MARK: - CRUD

    func addItem(_ item: ClothingItem) {
        wardrobeItems.append(item)
        // 异步上传到 Supabase
        Task {
            guard let userId = AuthService.shared.currentUserId else { return }
            let insert = InsertClothingItem(
                userId: userId,
                categoryId: nil,
                subCategoryId: nil,
                imageUrl: item.imageURL.isEmpty ? nil : item.imageURL,
                colors: item.colors,
                material: item.material,
                styleTags: item.styleTags,
                seasons: item.seasons.map(\.rawValue),
                occasions: item.occasions.map(\.rawValue),
                brand: item.brand
            )
            do {
                _ = try await service.addClothingItem(insert)
            } catch {
                errorMessage = "上传衣物失败：\(error.localizedDescription)"
            }
        }
    }

    func updateItem(_ item: ClothingItem) {
        if let index = wardrobeItems.firstIndex(where: { $0.id == item.id }) {
            var updated = item
            updated.updatedAt = Date()
            wardrobeItems[index] = updated
        }
    }

    func deleteItem(_ item: ClothingItem) {
        if let index = wardrobeItems.firstIndex(where: { $0.id == item.id }) {
            wardrobeItems[index].isActive = false
        }
        // 异步从 Supabase 删除
        Task {
            do {
                try await service.deleteClothingItem(id: item.id)
            } catch {
                errorMessage = "删除衣物失败：\(error.localizedDescription)"
            }
        }
    }

    func hardDeleteItem(_ item: ClothingItem) {
        wardrobeItems.removeAll { $0.id == item.id }
    }

    // MARK: - Outfit Records

    func addOutfitRecord(_ record: OutfitRecord) {
        // Remove existing today record
        outfitRecords.removeAll {
            Calendar.current.isDate($0.date, inSameDayAs: record.date)
        }
        outfitRecords.append(record)
        // Update wear count locally
        for itemID in record.itemIDs {
            if let index = wardrobeItems.firstIndex(where: { $0.id == itemID }) {
                wardrobeItems[index].wearCount += 1
                wardrobeItems[index].lastWornDate = record.date
            }
        }
        // 异步上传到 Supabase
        Task {
            guard let userId = AuthService.shared.currentUserId else { return }
            let formatter = ISO8601DateFormatter()
            let insert = InsertOutfitRecord(
                userId: userId,
                clothingIds: record.itemIDs,
                occasion: record.occasion,
                weather: record.weather?.conditionText,
                temperature: record.weather.map { Double($0.temperature) },
                notes: record.note,
                wornDate: formatter.string(from: record.date)
            )
            do {
                _ = try await service.addOutfitRecord(insert)
                // 更新每件衣物的穿着次数
                for itemID in record.itemIDs {
                    if let item = self.item(id: itemID) {
                        try? await service.updateClothingItem(
                            id: itemID,
                            wearCount: item.wearCount,
                            lastWornDate: record.date
                        )
                    }
                }
            } catch {
                errorMessage = "记录穿搭失败：\(error.localizedDescription)"
            }
        }
    }

    func selectRecommendation(_ recommendation: OutfitRecommendation) {
        let record = OutfitRecord(
            userId: recommendation.userId,
            date: Date(),
            itemIDs: recommendation.itemIDs,
            occasion: recommendation.occasion,
            weather: recommendation.weather,
            isFromRecommendation: true
        )
        addOutfitRecord(record)

        if let index = recommendations.firstIndex(where: { $0.id == recommendation.id }) {
            recommendations[index].isSelected = true
        }
    }

    // MARK: - Statistics

    var mostWornItems: [ClothingItem] {
        activeItems.sorted { $0.wearCount > $1.wearCount }.prefix(10).map { $0 }
    }

    var neverWornItems: [ClothingItem] {
        activeItems.filter { $0.wearCount == 0 }
    }

    var idleItems: [ClothingItem] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -60, to: Date())!
        return activeItems.filter { item in
            if item.wearCount == 0 { return true }
            if let lastWorn = item.lastWornDate, lastWorn < cutoff { return true }
            return false
        }
    }

    var consecutiveDays: Int {
        let sorted = outfitRecords.map(\.date).sorted(by: >)
        guard let first = sorted.first else { return 0 }
        var count = 0
        var current = first
        let calendar = Calendar.current
        for date in sorted {
            if calendar.isDate(date, inSameDayAs: current) {
                count += 1
                current = calendar.date(byAdding: .day, value: -1, to: date)!
            } else {
                break
            }
        }
        return count
    }

    // MARK: - Load Data from Supabase

    func loadData() async {
        guard AuthService.shared.isLoggedIn else { return }
        isLoading = true
        errorMessage = nil

        async let categoriesTask: () = loadCategories()
        async let itemsTask: () = loadItems()
        async let recordsTask: () = loadRecords()

        _ = await (categoriesTask, itemsTask, recordsTask)

        isLoading = false
    }

    private func loadCategories() async {
        do {
            categories = try await service.fetchCategories()
        } catch {
            errorMessage = "加载分类失败：\(error.localizedDescription)"
        }
    }

    private func loadItems() async {
        do {
            let items = try await service.fetchClothingItems()
            wardrobeItems = items.map { item in
                let catName = categories.first { $0.id == item.categoryId }?.name ?? "上衣"
                let subName = item.subCategoryId.flatMap { _ in
                    // 简化：直接用 subCategory 相关查找
                    item.styleTags.first ?? ""
                } ?? ""
                return item.toLocal(categoryName: catName, subCategoryName: subName)
            }
        } catch {
            errorMessage = "加载衣物失败：\(error.localizedDescription)"
            // 回退到 Mock 数据
            wardrobeItems = ClothingItem.mockItems
        }
    }

    private func loadRecords() async {
        do {
            let records = try await service.fetchOutfitRecords()
            outfitRecords = records.map { $0.toLocal() }
        } catch {
            errorMessage = "加载记录失败：\(error.localizedDescription)"
            outfitRecords = OutfitRecord.mockRecords
        }
    }

    /// 兼容旧代码，触发异步加载
    func loadMockData() {
        Task {
            await loadData()
        }
    }

    // MARK: - Seed Data Import

    /// 导入精选案例衣柜，返回成功导入的数量
    /// - 如果物品已存在（相同品类+子类），则跳过插入并更新本地 imageURL
    /// - 只插入不存在的物品
    func importSeedData() async -> Int {
        guard let userId = AuthService.shared.currentUserId else {
            errorMessage = "请先登录"
            return 0
        }

        let seedItems = SeedData.seedItems(for: userId.uuidString)
        isLoading = true
        errorMessage = nil
        var importedCount = 0

        // 确保数据已加载
        if wardrobeItems.isEmpty {
            await loadItems()
        }

        for seedItem in seedItems {
            // 检查是否已存在（通过品类+子类匹配）
            let existing = wardrobeItems.first {
                $0.category == seedItem.category && $0.subCategory == seedItem.subCategory
            }

            if let index = wardrobeItems.firstIndex(where: { $0.id == existing?.id }) {
                // 已存在 → 更新 imageURL（如果当前为空或与种子不同）
                if wardrobeItems[index].imageURL.isEmpty || wardrobeItems[index].imageURL != seedItem.imageURL {
                    wardrobeItems[index].imageURL = seedItem.imageURL
                    // 同时更新 Supabase 中的 image_url
                    let itemId = wardrobeItems[index].id
                    Task {
                        do {
                            try await service.updateClothingImageURL(id: itemId, imageUrl: seedItem.imageURL)
                        } catch {
                            print("更新图片URL失败 \(seedItem.displayName): \(error.localizedDescription)")
                        }
                    }
                }
                continue
            }

            let insert = InsertClothingItem(
                userId: userId,
                categoryId: nil,
                subCategoryId: nil,
                imageUrl: seedItem.imageURL.isEmpty ? nil : seedItem.imageURL,
                colors: seedItem.colors,
                material: seedItem.material,
                styleTags: seedItem.styleTags,
                seasons: seedItem.seasons.map(\.rawValue),
                occasions: seedItem.occasions.map(\.rawValue),
                brand: seedItem.brand
            )
            do {
                let remote = try await service.addClothingItem(insert)
                let catName = categories.first { $0.id == remote.categoryId }?.name ?? seedItem.category.rawValue
                let subName = seedItem.subCategory
                var local = remote.toLocal(categoryName: catName, subCategoryName: subName)
                // 用种子数据覆盖本地属性
                local.category = seedItem.category
                local.subCategory = seedItem.subCategory
                local.imageURL = seedItem.imageURL
                wardrobeItems.append(local)
                importedCount += 1
            } catch {
                // 单件失败不影响整体
                print("导入失败 \(seedItem.displayName): \(error.localizedDescription)")
            }
        }

        isLoading = false
        return importedCount
    }

    // MARK: - AI Recommendations

    /// 调用 AI 生成穿搭推荐
    func generateAIRecommendations(for occasion: Occasion? = nil) async {
        guard let userId = AuthService.shared.currentUserId else {
            errorMessage = "请先登录"
            return
        }
        guard wardrobeItems.count >= 3 else {
            recommendations = []
            return
        }

        let selectedOccasion = occasion ?? .commute
        isGeneratingAI = true
        errorMessage = nil

        do {
            let items = try await AIRecommendService.shared.generateRecommendations(
                userId: userId.uuidString,
                occasion: selectedOccasion.rawValue,
                weather: currentWeather.conditionText,
                temperature: currentWeather.temperature,
                humidity: currentWeather.humidity,
                city: currentWeather.city,
                count: 3
            )

            // 转换为 OutfitRecommendation
            let newRecommendations: [OutfitRecommendation] = items.compactMap { aiItem in
                let uuids = aiItem.itemIDs.compactMap { UUID(uuidString: $0) }
                guard !uuids.isEmpty else { return nil }
                return OutfitRecommendation(
                    userId: userId.uuidString,
                    date: Date(),
                    itemIDs: uuids,
                    occasion: selectedOccasion.rawValue,
                    reason: aiItem.reason,
                    weather: currentWeather,
                    outfitImageURL: aiItem.imageUrl
                )
            }

            if newRecommendations.isEmpty {
                recommendations = OutfitRecommendation.mockRecommendations
            } else {
                recommendations = newRecommendations

                // 异步为每套搭配生成效果图（不阻塞 UI）
                Task {
                    let topItems = activeItems
                    for i in recommendations.indices {
                        let rec = recommendations[i]
                        let matchedItems = topItems.filter { rec.itemIDs.contains($0.id) }
                        if let imageUrl = await AIRecommendService.shared.generateOutfitImage(
                            items: matchedItems,
                            occasion: selectedOccasion.rawValue
                        ) {
                            recommendations[i].outfitImageURL = imageUrl
                        }
                    }
                }
            }
        } catch {
            errorMessage = "AI推荐失败：\(error.localizedDescription)"
            // fallback 到 mock 推荐
            recommendations = OutfitRecommendation.mockRecommendations
        }

        isGeneratingAI = false
    }
}
