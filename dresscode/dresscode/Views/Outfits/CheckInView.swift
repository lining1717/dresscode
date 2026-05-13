import SwiftUI

struct CheckInView: View {
    @StateObject private var store = AppDataStore.shared
    @Environment(\.dismiss) var dismiss

    @State private var selectedItems: Set<UUID> = []
    @State private var selectedOccasion: Occasion = .commute
    @State private var rating: Int = 0
    @State private var note: String = ""

    private var groupedItems: [(ClothingCategory, [ClothingItem])] {
        let grouped = Dictionary(grouping: store.activeItems) { $0.category }
        return ClothingCategory.allCases.compactMap { category in
            if let items = grouped[category], !items.isEmpty {
                return (category, items)
            }
            return nil
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Today's Summary
                    HStack {
                        Text(Date().formatted(date: .complete, time: .omitted))
                            .font(.headline)
                        Spacer()
                        Text("\(selectedItems.count)件已选")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 16)

                    // Items by Category
                    ForEach(groupedItems, id: \.0) { category, items in
                        categorySection(category: category, items: items)
                    }

                    // Occasion Picker
                    occasionSection

                    // Rating
                    ratingSection

                    // Note
                    noteSection

                    // Save Button
                    Button {
                        saveRecord()
                    } label: {
                        Text("记录今日穿搭")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding(.horizontal, 16)
                    .disabled(selectedItems.isEmpty)
                }
                .padding(.vertical, 20)
            }
            .navigationTitle("记录穿搭")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
            }
        }
    }

    private func categorySection(category: ClothingCategory, items: [ClothingItem]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(category.rawValue)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(items) { item in
                        selectableItemCell(item)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func selectableItemCell(_ item: ClothingItem) -> some View {
        let isSelected = selectedItems.contains(item.id)
        return Button {
            if isSelected {
                selectedItems.remove(item.id)
            } else {
                selectedItems.insert(item.id)
            }
        } label: {
            VStack(spacing: 4) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(clothingColor(item.primaryColor))
                    .frame(width: 70, height: 85)
                    .overlay {
                        Image(systemName: item.category.icon)
                            .font(.title3)
                            .foregroundStyle(.white)
                    }
                    .overlay(alignment: .topTrailing) {
                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                                .background(Circle().fill(.white))
                                .font(.title3)
                                .padding(4)
                        }
                    }

                Text(item.displayName)
                    .font(.caption2)
                    .lineLimit(1)
                    .frame(width: 70)
            }
        }
        .buttonStyle(.plain)
    }

    private var occasionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("今日场景")
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Occasion.allCases, id: \.self) { occasion in
                        Button {
                            selectedOccasion = occasion
                        } label: {
                            Text(occasion.rawValue)
                                .font(.subheadline)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(
                                    selectedOccasion == occasion
                                    ? Color.accentColor : Color(.systemGray6)
                                )
                                .foregroundStyle(
                                    selectedOccasion == occasion ? .white : .primary
                                )
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private var ratingSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("今日评分")
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)

            HStack(spacing: 8) {
                ForEach(1...5, id: \.self) { star in
                    Button {
                        rating = star
                    } label: {
                        Image(systemName: star <= rating ? "star.fill" : "star")
                            .font(.title2)
                            .foregroundStyle(.yellow)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("备注（可选）")
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)

            TextField("写下今日穿搭感受...", text: $note, axis: .vertical)
                .lineLimit(2...4)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal, 16)
        }
    }

    private func saveRecord() {
        let record = OutfitRecord(
            userId: "user1",
            date: Date(),
            itemIDs: Array(selectedItems),
            occasion: selectedOccasion.rawValue,
            rating: rating > 0 ? rating : nil,
            note: note.isEmpty ? nil : note,
            isFromRecommendation: false
        )
        store.addOutfitRecord(record)
        dismiss()
    }
}

#Preview {
    CheckInView()
}
