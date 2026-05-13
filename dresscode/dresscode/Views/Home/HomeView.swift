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
                if store.isLoading {
                    Color.clear
                        .background(.ultraThinMaterial)
                        .overlay {
                            ProgressView("加载中...")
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
                .frame(height: 320)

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
            Text("还没有推荐方案")
                .foregroundStyle(.secondary)
            Text("请先在衣柜中添加衣物")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button {
                // Refresh data
                Task { await store.loadData() }
                currentCardIndex = 0
            } label: {
                Label("换一批", systemImage: "arrow.triangle.2.circlepath")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
            .disabled(store.todayRecommendations.isEmpty)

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

    var body: some View {
        VStack(spacing: 0) {
            // Items Grid (2x2)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(items) { item in
                    RoundedRectangle(cornerRadius: 10)
                        .fill(clothingColor(item.primaryColor))
                        .aspectRatio(1, contentMode: .fit)
                        .overlay {
                            VStack(spacing: 4) {
                                Image(systemName: item.category.icon)
                                    .font(.title2)
                                    .foregroundStyle(.white.opacity(0.8))
                                Text(item.displayName)
                                    .font(.caption2)
                                    .foregroundStyle(.white.opacity(0.8))
                            }
                        }
                }
            }
            .padding(12)

            Divider()
                .padding(.horizontal, 12)

            // Reason
            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(.yellow)
                Text(recommendation.reason)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                Spacer()
            }
            .padding(12)
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
    }
}

#Preview {
    HomeView()
}
