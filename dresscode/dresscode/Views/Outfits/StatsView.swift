import SwiftUI

struct StatsView: View {
    @StateObject private var store = AppDataStore.shared
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Utilization Card
                    utilizationCard

                    // Category Distribution
                    categoryDistribution

                    // Most Worn
                    mostWornSection

                    // Idle Items
                    idleItemsSection
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
            }
            .navigationTitle("数据统计")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }

    // MARK: - Utilization Card

    private var utilizationCard: some View {
        VStack(spacing: 12) {
            Text("衣柜利用率")
                .font(.headline)

            ZStack {
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 10)
                    .frame(width: 120, height: 120)

                Circle()
                    .trim(from: 0, to: store.wardrobeUtilization)
                    .stroke(
                        LinearGradient(colors: [.blue, .purple], startPoint: .top, endPoint: .bottom),
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .frame(width: 120, height: 120)
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 2) {
                    Text(String(format: "%.0f%%", store.wardrobeUtilization * 100))
                        .font(.title)
                        .fontWeight(.bold)
                    Text("近30天")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Text("\(store.totalItems)件衣物 · 已穿\(Int(store.wardrobeUtilization * Double(store.totalItems)))件")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Category Distribution

    private var categoryDistribution: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("品类分布")
                .font(.headline)

            let maxCount = store.categoryCounts.map(\.1).max() ?? 1
            ForEach(store.categoryCounts, id: \.0) { category, count in
                VStack(spacing: 6) {
                    HStack {
                        Image(systemName: category.icon)
                            .frame(width: 20)
                        Text(category.rawValue)
                            .font(.subheadline)
                        Spacer()
                        Text("\(count)件")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    GeometryReader { geo in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [.accentColor, .purple.opacity(0.6)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(CGFloat(count) / CGFloat(maxCount) * geo.size.width, 4))
                    }
                    .frame(height: 8)
                }
            }
        }
        .padding(16)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Most Worn

    private var mostWornSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("穿着排行 TOP 5")
                .font(.headline)

            mostWornList
        }
        .padding(16)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private var mostWornList: some View {
        let topItems = Array(store.mostWornItems.prefix(5))
        if topItems.isEmpty {
            Text("暂无数据")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 20)
        } else {
            ForEach(topItems.indices, id: \.self) { index in
                let item = topItems[index]
                HStack(spacing: 12) {
                    Text("#\(index + 1)")
                        .font(.headline)
                        .foregroundStyle(index < 3 ? Color.orange : .secondary)
                        .frame(width: 30, alignment: .leading)

                    RoundedRectangle(cornerRadius: 6)
                        .fill(clothingColor(item.primaryColor))
                        .frame(width: 36, height: 44)
                        .overlay {
                            Image(systemName: item.category.icon)
                                .font(.caption)
                                .foregroundStyle(.white)
                        }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.displayName)
                            .font(.subheadline)
                        Text("最后穿着: " + (item.lastWornDate?.formatted(date: .numeric, time: .omitted) ?? "暂无"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text("\(item.wearCount)次")
                        .font(.headline)
                        .foregroundStyle(Color.accentColor)
                }
                .padding(.vertical, 6)

                if index < min(topItems.count - 1, 4) {
                    Divider()
                }
            }
        }
    }

    // MARK: - Idle Items

    private var idleItemsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("闲置提醒")
                    .font(.headline)
                Spacer()
                if !store.idleItems.isEmpty {
                    Text("\(store.idleItems.count)件")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.1))
                        .clipShape(Capsule())
                }
            }

            if store.idleItems.isEmpty {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Text("没有闲置衣物，表现不错！")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 10)
            } else {
                Text("以下衣物超过60天未穿，考虑搭配使用或断舍离：")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                ForEach(store.idleItems.prefix(8)) { item in
                    HStack(spacing: 10) {
                        Circle()
                            .fill(.orange)
                            .frame(width: 6, height: 6)
                        Text(item.displayName)
                            .font(.subheadline)
                        Spacer()
                        Text("\(item.wearCount)次")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding(16)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    StatsView()
}
