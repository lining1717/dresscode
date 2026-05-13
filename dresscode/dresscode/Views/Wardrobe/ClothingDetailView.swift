import SwiftUI

struct ClothingDetailView: View {
    @StateObject private var store = AppDataStore.shared
    @State var item: ClothingItem
    @State private var showDeleteAlert = false
    @State private var showEditSheet = false
    @State private var showWearSuccess = false
    @Environment(\.dismiss) var dismiss

    init(item: ClothingItem) {
        _item = State(initialValue: item)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Image placeholder
                imageSection

                // Info Section
                infoSection

                // Stats Section
                statsSection

                // Action Buttons
                actionSection
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 30)
        }
        .navigationTitle(item.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("编辑信息") {
                        showEditSheet = true
                    }
                    Button("删除", role: .destructive) {
                        showDeleteAlert = true
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            EditClothingView(item: $item)
        }
        .alert("确认删除", isPresented: $showDeleteAlert) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                store.deleteItem(item)
                dismiss()
            }
        } message: {
            Text("删除后可在30天内恢复")
        }
        .overlay {
            if showWearSuccess {
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.green)
                    Text("已记录今日穿搭")
                        .font(.headline)
                }
                .padding(32)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(radius: 8)
                .transition(.scale.combined(with: .opacity))
            }
        }
    }

    // MARK: - Image Section

    private var imageSection: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(clothingColor(item.primaryColor))
            .aspectRatio(3/4, contentMode: .fit)
            .overlay {
                Image(systemName: item.category.icon)
                    .font(.system(size: 60))
                    .foregroundStyle(.white.opacity(0.7))
            }
    }

    // MARK: - Info Section

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Category
            infoRow(icon: "tag.fill", label: "品类", value: "\(item.category.rawValue) · \(item.subCategory)")

            Divider()

            // Color
            infoRow(icon: "paintpalette.fill", label: "颜色", value: item.colors.joined(separator: " · "))

            Divider()

            // Material
            if let material = item.material {
                infoRow(icon: "scissors", label: "材质", value: material)
                Divider()
            }

            // Style
            if !item.styleTags.isEmpty {
                infoRow(icon: "sparkles", label: "风格", value: item.styleText)
                Divider()
            }

            // Season
            infoRow(icon: "thermometer.medium", label: "季节", value: item.seasonText)

            Divider()

            // Occasion
            infoRow(icon: "mappin.and.ellipse", label: "场景", value: item.occasionText)

            // Brand
            if let brand = item.brand {
                Divider()
                infoRow(icon: "building.2.fill", label: "品牌", value: brand)
            }

            // Custom Tags
            if !item.customTags.isEmpty {
                Divider()
                infoRow(icon: "tag", label: "标签", value: item.customTags.joined(separator: " · "))
            }
        }
        .padding(16)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Stats Section

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("穿着统计")
                .font(.headline)

            HStack(spacing: 30) {
                statItem(title: "累计穿着", value: "\(item.wearCount)次")
                statItem(title: "最近穿着", value: item.lastWornDate?.formatted(date: .numeric, time: .omitted) ?? "暂无")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func statItem(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.body)
                .fontWeight(.medium)
        }
    }

    // MARK: - Action Section

    private var actionSection: some View {
        VStack(spacing: 12) {
            Button {
                let record = OutfitRecord(
                    userId: "user1",
                    date: Date(),
                    itemIDs: [item.id],
                    occasion: nil,
                    isFromRecommendation: false
                )
                store.addOutfitRecord(record)
                // Refresh item to show updated wear count
                if let updated = store.item(id: item.id) {
                    item = updated
                }
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    showWearSuccess = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                    withAnimation { showWearSuccess = false }
                }
            } label: {
                Label("今天穿这件", systemImage: "checkmark.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
    }

    // MARK: - Info Row

    private func infoRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .frame(width: 20)
                .foregroundStyle(.secondary)
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 40, alignment: .leading)
            Text(value)
                .font(.subheadline)
            Spacer()
        }
    }
}

// MARK: - Edit Clothing View

struct EditClothingView: View {
    @Binding var item: ClothingItem
    @Environment(\.dismiss) var dismiss

    @State private var subCategory: String
    @State private var primaryColor: String
    @State private var selectedCategory: ClothingCategory
    @State private var material: String
    @State private var brand: String
    @State private var customTagsText: String
    @State private var selectedSeasons: Set<Season>
    @State private var selectedOccasions: Set<Occasion>

    let allStyles = ["简约", "商务", "休闲", "优雅", "甜美", "运动", "复古", "街头", "波西米亚", "学院"]
    @State private var selectedStyles: Set<String>

    init(item: Binding<ClothingItem>) {
        _item = item
        let i = item.wrappedValue
        _subCategory = State(initialValue: i.subCategory)
        _primaryColor = State(initialValue: i.primaryColor)
        _selectedCategory = State(initialValue: i.category)
        _material = State(initialValue: i.material ?? "")
        _brand = State(initialValue: i.brand ?? "")
        _customTagsText = State(initialValue: i.customTags.joined(separator: ", "))
        _selectedSeasons = State(initialValue: Set(i.seasons))
        _selectedOccasions = State(initialValue: Set(i.occasions))
        _selectedStyles = State(initialValue: Set(i.styleTags))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("子品类名称", text: $subCategory)
                    TextField("主色", text: $primaryColor)
                    Picker("品类", selection: $selectedCategory) {
                        ForEach(ClothingCategory.allCases, id: \.self) { cat in
                            Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                        }
                    }
                    TextField("材质", text: $material)
                    TextField("品牌（选填）", text: $brand)
                }

                Section("风格标签") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 8) {
                        ForEach(allStyles, id: \.self) { style in
                            Button {
                                if selectedStyles.contains(style) {
                                    selectedStyles.remove(style)
                                } else {
                                    selectedStyles.insert(style)
                                }
                            } label: {
                                Text(style)
                                    .font(.subheadline)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .frame(maxWidth: .infinity)
                                    .background(selectedStyles.contains(style) ? Color.accentColor.opacity(0.15) : Color(.systemGray6))
                                    .foregroundStyle(selectedStyles.contains(style) ? Color.accentColor : .primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }

                Section("适用季节") {
                    HStack(spacing: 8) {
                        ForEach(Season.allCases.filter { $0 != .allSeason }, id: \.self) { season in
                            Button {
                                if selectedSeasons.contains(season) {
                                    selectedSeasons.remove(season)
                                } else {
                                    selectedSeasons.insert(season)
                                }
                            } label: {
                                Text(season.rawValue)
                                    .font(.subheadline)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 6)
                                    .background(selectedSeasons.contains(season) ? Color.accentColor : Color(.systemGray6))
                                    .foregroundStyle(selectedSeasons.contains(season) ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }

                Section("适用场景") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 8) {
                        ForEach(Occasion.allCases, id: \.self) { occasion in
                            Button {
                                if selectedOccasions.contains(occasion) {
                                    selectedOccasions.remove(occasion)
                                } else {
                                    selectedOccasions.insert(occasion)
                                }
                            } label: {
                                Text(occasion.rawValue)
                                    .font(.subheadline)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 6)
                                    .background(selectedOccasions.contains(occasion) ? Color.accentColor : Color(.systemGray6))
                                    .foregroundStyle(selectedOccasions.contains(occasion) ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }

                Section("自定义标签") {
                    TextField("逗号分隔", text: $customTagsText)
                }
            }
            .navigationTitle("编辑信息")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存") {
                        save()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func save() {
        item.subCategory = subCategory
        item.primaryColor = primaryColor
        item.category = selectedCategory
        item.material = material.isEmpty ? nil : material
        item.brand = brand.isEmpty ? nil : brand
        item.styleTags = Array(selectedStyles)
        item.seasons = Array(selectedSeasons)
        item.occasions = Array(selectedOccasions)
        item.customTags = customTagsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        item.updatedAt = Date()
    }
}

#Preview {
    NavigationStack {
        ClothingDetailView(item: ClothingItem.mockItems[0])
    }
}
