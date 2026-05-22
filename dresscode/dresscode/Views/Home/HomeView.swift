import SwiftUI

struct HomeView: View {
    @StateObject private var store = AppDataStore.shared
    @State private var selectedOccasion: Occasion = .commute
    @State private var currentCardIndex: Int = 0
    @State private var showCheckInSuccess = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Weather Bar
                    weatherBar

                    // Scene Picker
                    scenePicker

                    // Recommendation Cards
                    recommendationCards

                    // Action Buttons
                    actionButtons
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
            }
            .navigationTitle("今日推荐")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await store.loadData() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(store.isLoading)
                }
            }
            .overlay {
                if store.isLoading || store.isGeneratingAI {
                    Color.clear
                        .background(.ultraThinMaterial)
                        .overlay {
                            if store.isGeneratingAI {
                                VStack(spacing: 12) {
                                    ProgressView()
                                    Text("AI 正在为你搭配...")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            } else {
                                ProgressView("加载中...")
                            }
                        }
                }
            }
            .overlay {
                if showCheckInSuccess {
                    checkInOverlay
                }
            }
        }
    }

    // MARK: - Weather Bar

    private var weatherBar: some View {
        HStack(spacing: 12) {
            Image(systemName: store.currentWeather.weatherIcon)
                .font(.title)
                .foregroundStyle(.orange)

            VStack(alignment: .leading, spacing: 2) {
                Text(store.currentWeather.summary)
                    .font(.headline)
                Text(store.currentWeather.dressingTip)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(store.currentWeather.temperatureLow)° / \(store.currentWeather.temperatureHigh)°")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [Color.blue.opacity(0.08), Color.blue.opacity(0.03)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Scene Picker

    private var scenePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("今日场景")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Occasion.allCases, id: \.self) { occasion in
                        Button {
                            withAnimation { selectedOccasion = occasion }
                            Task { await store.generateAIRecommendations(for: occasion) }
                        } label: {
                            Text(occasion.rawValue)
                                .font(.subheadline)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(
                                    selectedOccasion == occasion
                                    ? Color.accentColor
                                    : Color(.systemGray6)
                                )
                                .foregroundStyle(
                                    selectedOccasion == occasion
                                    ? .white
                                    : .primary
                                )
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
    }

    // MARK: - Recommendation Cards

    private var recommendationCards: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("为你推荐")
                .font(.headline)

            if store.todayRecommendations.isEmpty {
                emptyRecommendations
            } else {
                TabView(selection: $currentCardIndex) {
                    ForEach(Array(store.todayRecommendations.enumerated()), id: \.element.id) { index, recommendation in
                        RecommendationCard(
                            recommendation: recommendation,
                            items: store.items(for: recommendation.itemIDs)
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .frame(minHeight: 420)

                // Page indicator
                HStack(spacing: 6) {
                    ForEach(0..<store.todayRecommendations.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentCardIndex ? Color.accentColor : Color(.systemGray4))
                            .frame(width: 6, height: 6)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var emptyRecommendations: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkles")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            if store.wardrobeItems.count < 3 {
                Text("衣柜衣物不足")
                    .foregroundStyle(.secondary)
                Text("请先在衣柜中添加至少3件衣物")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if store.isGeneratingAI {
                ProgressView("AI 正在为你搭配...")
                    .foregroundStyle(.secondary)
            } else {
                Text("还没有推荐方案")
                    .foregroundStyle(.secondary)
                Button("让 AI 帮我搭配") {
                    Task { await store.generateAIRecommendations(for: selectedOccasion) }
                }
                .buttonStyle(.bordered)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button {
                // AI 重新生成推荐
                Task { await store.generateAIRecommendations(for: selectedOccasion) }
                currentCardIndex = 0
            } label: {
                HStack {
                    if store.isGeneratingAI {
                        ProgressView()
                            .scaleEffect(0.7)
                            .tint(.secondary)
                    }
                    Label("换一批", systemImage: "sparkles")
                }
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
            .disabled(store.todayRecommendations.isEmpty || store.isGeneratingAI)

            Button {
                guard currentCardIndex < store.todayRecommendations.count else { return }
                let recommendation = store.todayRecommendations[currentCardIndex]
                store.selectRecommendation(recommendation)
                withAnimation {
                    showCheckInSuccess = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation { showCheckInSuccess = false }
                }
            } label: {
                Label("就穿这套", systemImage: "checkmark")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(store.todayRecommendations.isEmpty)
        }
    }

    // MARK: - Check In Overlay

    private var checkInOverlay: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.green)
            Text("打卡成功！")
                .font(.title2)
                .fontWeight(.bold)
            Text("今日穿搭已记录")
                .foregroundStyle(.secondary)
        }
        .padding(40)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(radius: 10)
    }
}

// MARK: - Recommendation Card

struct RecommendationCard: View {
    let recommendation: OutfitRecommendation
    let items: [ClothingItem]
    private static let cacheBuster = UUID().uuidString

    private func cacheBustURL(_ urlString: String) -> URL? {
        guard let raw = URL(string: urlString), !urlString.isEmpty else { return nil }
        var comps = URLComponents(url: raw, resolvingAgainstBaseURL: false)
        comps?.queryItems = [URLQueryItem(name: "_cb", value: Self.cacheBuster)]
        return comps?.url
    }

    var body: some View {
        VStack(spacing: 0) {
            // 穿搭效果图 / 加载态 / 单品网格 fallback
            if let urlStr = recommendation.outfitImageURL, let url = cacheBustURL(urlStr) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    case .failure:
                        itemsGrid
                    case .empty:
                        loadingPlaceholder
                    @unknown default:
                        itemsGrid
                    }
                }
            } else if items.isEmpty {
                loadingPlaceholder
            } else {
                itemsGrid
            }

            Divider()
                .padding(.horizontal, 12)

            // Reason
            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(.yellow)
                Text(recommendation.reason)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
                Spacer()
            }
            .padding(12)

            // 单品名称列表
            if !items.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(items) { item in
                            Text(item.displayName)
                                .font(.caption2)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(clothingColor(item.primaryColor).opacity(0.15))
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 10)
                }
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
    }

    // 单品网格（图片未加载时的 fallback）
    private var itemsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
            ForEach(items) { item in
                if let url = cacheBustURL(item.imageURL) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(1, contentMode: .fill)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        case .failure, .empty:
                            colorGridItem(item)
                        @unknown default:
                            colorGridItem(item)
                        }
                    }
                } else {
                    colorGridItem(item)
                }
            }
        }
        .padding(12)
    }

    private func colorGridItem(_ item: ClothingItem) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(clothingColor(item.primaryColor))
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                VStack(spacing: 2) {
                    Image(systemName: item.category.icon)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.8))
                    Text(item.displayName)
                        .font(.system(size: 8))
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
    }

    // AI 生成效果图加载态
    private var loadingPlaceholder: some View {
        RoundedRectangle(cornerRadius: 0)
            .fill(Color(.systemGray6))
            .aspectRatio(3/4, contentMode: .fit)
            .overlay {
                VStack(spacing: 8) {
                    ProgressView()
                    Text("AI 正在生成穿搭效果图...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
    }
}

#Preview {
    HomeView()
}
