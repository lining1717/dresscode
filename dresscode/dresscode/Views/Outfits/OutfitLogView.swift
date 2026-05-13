import SwiftUI

struct OutfitLogView: View {
    @StateObject private var store = AppDataStore.shared
    @State private var selectedDate: Date? = nil
    @State private var showCheckInSheet = false
    @State private var showStatsSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Summary Card
                    summaryCard

                    // Calendar
                    calendarSection

                    // Recent Records
                    recentRecordsSection
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
            }
            .navigationTitle("穿搭记录")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 12) {
                        Button {
                            showStatsSheet = true
                        } label: {
                            Image(systemName: "chart.bar.fill")
                        }

                        Button {
                            showCheckInSheet = true
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $showCheckInSheet) {
                CheckInView()
            }
            .sheet(isPresented: $showStatsSheet) {
                StatsView()
            }
        }
    }

    // MARK: - Summary Card

    private var summaryCard: some View {
        HStack(spacing: 20) {
            summaryItem(
                title: "累计记录",
                value: "\(store.outfitRecords.count)",
                unit: "天",
                color: .accentColor
            )
            Divider()
            summaryItem(
                title: "连续打卡",
                value: "\(store.consecutiveDays)",
                unit: "天",
                color: .green
            )
            Divider()
            summaryItem(
                title: "衣柜利用率",
                value: String(format: "%.0f", store.wardrobeUtilization * 100),
                unit: "%",
                color: .orange
            )
        }
        .padding(20)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func summaryItem(title: String, value: String, unit: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(color)
            HStack(spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(unit)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Calendar Section

    private var calendarSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("本月记录")
                .font(.headline)

            // Simple month grid
            MonthCalendarView(
                records: store.outfitRecords,
                selectedDate: $selectedDate
            )

            // Selected date detail
            if let selectedDate = selectedDate,
               let record = store.outfitRecords.first(where: {
                   Calendar.current.isDate($0.date, inSameDayAs: selectedDate)
               }) {
                dateDetailCard(record: record)
            }
        }
    }

    private func dateDetailCard(record: OutfitRecord) -> some View {
        let items = store.items(for: record.itemIDs)
        return VStack(alignment: .leading, spacing: 10) {
            Text(record.date.formatted(date: .complete, time: .omitted))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(items) { item in
                        VStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(clothingColor(item.primaryColor))
                                .frame(width: 50, height: 60)
                                .overlay {
                                    Image(systemName: item.category.icon)
                                        .font(.caption)
                                        .foregroundStyle(.white)
                                }
                            Text(item.displayName)
                                .font(.caption2)
                                .lineLimit(1)
                                .frame(width: 50)
                        }
                    }
                }
            }

            if let occasion = record.occasion {
                Text("场景：\(occasion)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if let rating = record.rating {
                Text("评分：" + String(repeating: "⭐", count: rating))
                    .font(.caption)
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Recent Records

    private var recentRecordsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("最近记录")
                .font(.headline)

            if store.outfitRecords.isEmpty {
                Text("还没有穿搭记录")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 30)
            } else {
                ForEach(store.outfitRecords.sorted(by: { $0.date > $1.date })) { record in
                    recordRow(record)
                }
            }
        }
    }

    private func recordRow(_ record: OutfitRecord) -> some View {
        let items = store.items(for: record.itemIDs)
        return HStack(spacing: 12) {
            // Date
            VStack(spacing: 2) {
                Text(record.date.formatted(.dateTime.day()))
                    .font(.title3)
                    .fontWeight(.bold)
                Text(record.date.formatted(.dateTime.weekday(.abbreviated)))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(width: 40)

            // Items
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    ForEach(items) { item in
                        RoundedRectangle(cornerRadius: 6)
                            .fill(clothingColor(item.primaryColor))
                            .frame(width: 32, height: 40)
                            .overlay {
                                Image(systemName: item.category.icon)
                                    .font(.caption2)
                                    .foregroundStyle(.white)
                            }
                    }
                }
            }

            Spacer()

            // Rating
            if let rating = record.rating {
                HStack(spacing: 2) {
                    ForEach(0..<rating, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundStyle(.yellow)
                    }
                }
            }

            // From AI
            if record.isFromRecommendation {
                Image(systemName: "sparkles")
                    .font(.caption)
                    .foregroundStyle(.purple)
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Month Calendar View

struct MonthCalendarView: View {
    let records: [OutfitRecord]
    @Binding var selectedDate: Date?

    private var daysInMonth: [Date] {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.year, .month], from: now)
        guard let startOfMonth = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: startOfMonth) else {
            return []
        }
        return range.compactMap { day in
            calendar.date(byAdding: .day, value: day - 1, to: startOfMonth)
        }
    }

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    private let weekDays = ["日", "一", "二", "三", "四", "五", "六"]

    var body: some View {
        VStack(spacing: 6) {
            // Weekday headers
            HStack {
                ForEach(weekDays, id: \.self) { day in
                    Text(day)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }

            // Day grid
            LazyVGrid(columns: columns, spacing: 4) {
                // Add empty cells for offset
                if let firstDay = daysInMonth.first {
                    let weekday = Calendar.current.component(.weekday, from: firstDay)
                    ForEach(0..<weekday-1, id: \.self) { _ in
                        Color.clear
                            .frame(height: 36)
                    }
                }

                ForEach(daysInMonth, id: \.self) { date in
                    dayCell(date)
                }
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func dayCell(_ date: Date) -> some View {
        let hasRecord = records.contains {
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }
        let isToday = Calendar.current.isDateInToday(date)
        let isSelected = selectedDate.map { Calendar.current.isDate($0, inSameDayAs: date) } ?? false
        let day = Calendar.current.component(.day, from: date)

        return Button {
            selectedDate = hasRecord ? date : nil
        } label: {
            Text("\(day)")
                .font(.caption)
                .fontWeight(isToday ? .bold : .regular)
                .frame(height: 36)
                .frame(maxWidth: .infinity)
                .background(
                    Group {
                        if isSelected {
                            Color.accentColor
                        } else if isToday {
                            Color.accentColor.opacity(0.2)
                        } else {
                            Color.clear
                        }
                    }
                )
                .foregroundStyle(isSelected ? .white : isToday ? Color.accentColor : .primary)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(alignment: .bottom) {
                    if hasRecord {
                        Circle()
                            .fill(isSelected ? .white : Color.accentColor)
                            .frame(width: 4, height: 4)
                            .padding(.bottom, 2)
                    }
                }
        }
        .disabled(!hasRecord)
    }
}

#Preview {
    OutfitLogView()
}
