import SwiftUI

struct WardrobeView: View {
    @StateObject private var store = AppDataStore.shared
    @State private var selectedCategory: ClothingCategory? = nil
    @State private var selectedSeason: Season? = nil
    @State private var selectedOccasion: Occasion? = nil
    @State private var selectedColor: String? = nil
    @State private var searchText: String = ""
    @State private var showAddSheet: Bool = false
    @State private var showFilterSheet: Bool = false
    @State private var showCategoryPicker: Bool = false

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Category Tabs
                categoryTabs

                // Filter Bar
                filterBar

                // Items Grid
                itemsGrid
            }
            .navigationTitle("我的衣柜")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text("\(store.totalItems)件")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddClothingView()
            }
            .sheet(isPresented: $showFilterSheet) {
                FilterSheetView(
                    selectedSeason: $selectedSeason,
                    selectedOccasion: $selectedOccasion,
                    selectedColor: $selectedColor,
                    availableColors: availableColors
                )
            }
            .searchable(text: $searchText, prompt: "搜索衣物")
        }
    }

    private var availableColors: [String] {
        let allColors = store.activeItems.map(\.primaryColor)
        return Array(Set(allColors)).sorted()
    }

    // MARK: - Category Tabs

    private var categoryTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                CategoryChip(
                    title: "全部",
                    count: store.totalItems,
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }

                ForEach(ClothingCategory.allCases, id: \.self) { category in
                    CategoryChip(
                        title: category.rawValue,
                        count: store.count(for: category),
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }

    // MARK: - Filter Bar

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(label: "颜色", icon: "paintpalette.fill") {
                    showFilterSheet = true
                }
                FilterChip(label: "季节", icon: "thermometer.medium") {
                    showFilterSheet = true
                }
                FilterChip(label: "场景", icon: "mappin.and.ellipse") {
                    showFilterSheet = true
                }

                if selectedSeason != nil || selectedOccasion != nil || selectedColor != nil {
                    Button("清除筛选") {
                        selectedSeason = nil
                        selectedOccasion = nil
                        selectedColor = nil
                    }
                    .font(.caption)
                    .foregroundStyle(.red)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
    }

    // MARK: - Items Grid

    private var itemsGrid: some View {
        let items = store.filteredItems(
            category: selectedCategory,
            season: selectedSeason,
            occasion: selectedOccasion,
            color: selectedColor,
            searchText: searchText
        )

        return Group {
            if items.isEmpty {
                emptyState
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(items) { item in
                            NavigationLink(destination: ClothingDetailView(item: item)) {
                                ClothingCell(item: item)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "tshirt")
                .font(.system(size: 50))
                .foregroundStyle(.secondary)
            Text("衣柜还是空的")
                .font(.title3)
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                Button("添加第一件衣物") {
                    showAddSheet = true
                }
                .buttonStyle(.bordered)

                Button {
                    Task {
                        let count = await store.importSeedData()
                        if count > 0 {
                            // 导入成功，列表自动刷新
                        }
                    }
                } label: {
                    if store.isLoading {
                        ProgressView()
                            .scaleEffect(0.8)
                    }
                    Text("导入案例衣柜")
                }
                .buttonStyle(.borderedProminent)
                .disabled(store.isLoading)
            }
        }
        .frame(maxHeight: .infinity)
    }
}

// MARK: - Category Chip

struct CategoryChip: View {
    let title: String
    let count: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(title)
                Text("\(count)")
                    .font(.caption2)
                    .foregroundStyle(isSelected ? .white.opacity(0.8) : .secondary)
            }
            .font(.subheadline)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentColor : Color(.systemGray6))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(Capsule())
        }
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let label: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                Text(label)
            }
            .font(.caption)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(.systemGray6))
            .clipShape(Capsule())
        }
        .foregroundStyle(.secondary)
    }
}

// MARK: - Clothing Cell

struct ClothingCell: View {
    let item: ClothingItem
    // 每次启动/刷新后会变化，用于跳过 AsyncImage 缓存
    private static let cacheBuster = UUID().uuidString

    private var displayURL: URL? {
        guard let raw = URL(string: item.imageURL), !item.imageURL.isEmpty else { return nil }
        var comps = URLComponents(url: raw, resolvingAgainstBaseURL: false)
        comps?.queryItems = [URLQueryItem(name: "_cb", value: Self.cacheBuster)]
        return comps?.url
    }

    private var colorPlaceholder: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(clothingColor(item.primaryColor))
            .aspectRatio(3/4, contentMode: .fit)
            .overlay {
                Image(systemName: item.category.icon)
                    .font(.largeTitle)
                    .foregroundStyle(.white.opacity(0.7))
            }
    }

    var body: some View {
        VStack(spacing: 6) {
            // 真实图片 或 色块占位
            if let url = displayURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(3/4, contentMode: .fill)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    case .failure, .empty:
                        colorPlaceholder
                    @unknown default:
                        colorPlaceholder
                    }
                }
            } else {
                colorPlaceholder
            }

            VStack(spacing: 2) {
                Text(item.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .lineLimit(1)

                Text(item.occasionText)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }
}

// MARK: - Filter Sheet

struct FilterSheetView: View {
    @Binding var selectedSeason: Season?
    @Binding var selectedOccasion: Occasion?
    @Binding var selectedColor: String?
    let availableColors: [String]
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Color Section
                        filterSection(title: "颜色") {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 8) {
                                SelectChip(label: "全部", isSelected: selectedColor == nil) {
                                    selectedColor = nil
                                }
                                ForEach(availableColors, id: \.self) { color in
                                    SelectChip(label: color, isSelected: selectedColor == color) {
                                        selectedColor = selectedColor == color ? nil : color
                                    }
                                }
                            }
                        }

                        // Season Section
                        filterSection(title: "季节") {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 8) {
                                SelectChip(label: "全部", isSelected: selectedSeason == nil) {
                                    selectedSeason = nil
                                }
                                ForEach(Season.allCases.filter { $0 != .allSeason }, id: \.self) { season in
                                    SelectChip(label: season.rawValue, isSelected: selectedSeason == season) {
                                        selectedSeason = selectedSeason == season ? nil : season
                                    }
                                }
                            }
                        }

                        // Occasion Section
                        filterSection(title: "场景") {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 8) {
                                SelectChip(label: "全部", isSelected: selectedOccasion == nil) {
                                    selectedOccasion = nil
                                }
                                ForEach(Occasion.allCases, id: \.self) { occasion in
                                    SelectChip(label: occasion.rawValue, isSelected: selectedOccasion == occasion) {
                                        selectedOccasion = selectedOccasion == occasion ? nil : occasion
                                    }
                                }
                            }
                        }
                    }
                    .padding(16)
                }

                // Bottom bar
                VStack(spacing: 12) {
                    if selectedSeason != nil || selectedOccasion != nil || selectedColor != nil {
                        Button(role: .destructive) {
                            selectedSeason = nil
                            selectedOccasion = nil
                            selectedColor = nil
                        } label: {
                            Text("清除所有筛选")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }

                    Button {
                        dismiss()
                    } label: {
                        Text("确定")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
                .padding(16)
                .background(.regularMaterial)
            }
            .navigationTitle("筛选条件")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func filterSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
            content()
        }
    }
}

// MARK: - Select Chip (for filter sheet)

struct SelectChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color(.systemGray6))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}

// MARK: - Previews

#Preview {
    WardrobeView()
}
