import Foundation
import Supabase

/// 封装所有 Supabase 数据库操作
@MainActor
final class SupabaseService {
    static let shared = SupabaseService()

    private init() {}

    // MARK: - Categories

    func fetchCategories() async throws -> [CategoryRecord] {
        try await supabase
            .from("categories")
            .select()
            .order("sort_order")
            .execute()
            .value
    }

    func fetchSubCategories(categoryId: UUID) async throws -> [SubCategoryRecord] {
        try await supabase
            .from("sub_categories")
            .select()
            .eq("category_id", value: categoryId)
            .order("sort_order")
            .execute()
            .value
    }

    // MARK: - Clothing Items

    func fetchClothingItems() async throws -> [SupabaseClothingItem] {
        try await supabase
            .from("clothing_items")
            .select()
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func addClothingItem(_ item: InsertClothingItem) async throws -> SupabaseClothingItem {
        try await supabase
            .from("clothing_items")
            .insert(item)
            .select()
            .single()
            .execute()
            .value
    }

    func updateClothingItem(id: UUID, wearCount: Int, lastWornDate: Date) async throws {
        let formatter = ISO8601DateFormatter()
        let update = UpdateClothingWear(
            wearCount: wearCount,
            lastWornDate: formatter.string(from: lastWornDate),
            updatedAt: formatter.string(from: Date())
        )
        try await supabase
            .from("clothing_items")
            .update(update)
            .eq("id", value: id)
            .execute()
    }

    func updateClothingImageURL(id: UUID, imageUrl: String) async throws {
        try await supabase
            .from("clothing_items")
            .update(UpdateClothingImageURL(imageUrl: imageUrl))
            .eq("id", value: id)
            .execute()
    }

    func deleteClothingItem(id: UUID) async throws {
        try await supabase
            .from("clothing_items")
            .delete()
            .eq("id", value: id)
            .execute()
    }

    // MARK: - Outfit Records

    func fetchOutfitRecords() async throws -> [SupabaseOutfitRecord] {
        try await supabase
            .from("outfit_records")
            .select()
            .order("worn_date", ascending: false)
            .execute()
            .value
    }

    func addOutfitRecord(_ record: InsertOutfitRecord) async throws -> SupabaseOutfitRecord {
        try await supabase
            .from("outfit_records")
            .insert(record)
            .select()
            .single()
            .execute()
            .value
    }

    // MARK: - Statistics

    func fetchMostWorn(limit: Int = 10) async throws -> [SupabaseClothingItem] {
        try await supabase
            .from("clothing_items")
            .select()
            .order("wear_count", ascending: false)
            .limit(limit)
            .execute()
            .value
    }

    func fetchIdleItems(daysThreshold: Int = 60) async throws -> [SupabaseClothingItem] {
        let thresholdDate = Calendar.current.date(byAdding: .day, value: -daysThreshold, to: Date())!
        let formatter = ISO8601DateFormatter()
        return try await supabase
            .from("clothing_items")
            .select()
            .lt("last_worn_date", value: formatter.string(from: thresholdDate))
            .execute()
            .value
    }

    // MARK: - Image Upload

    func uploadImage(data: Data, fileName: String) async throws -> String {
        try await supabase.storage
            .from("clothing-images")
            .upload(
                path: fileName,
                file: data,
                options: FileOptions(contentType: "image/jpeg")
            )

        return try supabase.storage
            .from("clothing-images")
            .getPublicURL(path: fileName)
            .absoluteString
    }
}
