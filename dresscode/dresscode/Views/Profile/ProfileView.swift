import SwiftUI
import Supabase

struct ProfileView: View {
    @StateObject private var store = AppDataStore.shared
    @StateObject private var auth = AuthService.shared
    @State private var showStyleSettings = false
    @State private var showNotifications = false
    @State private var showLogoutAlert = false

    var body: some View {
        NavigationStack {
            List {
                // User Info Header
                Section {
                    HStack(spacing: 14) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(Color.accentColor)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(auth.currentUser?.email ?? "我的衣橱")
                                .font(.title3)
                                .fontWeight(.bold)
                            Text("\(store.totalItems)件衣物 · \(store.outfitRecords.count)天记录")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }

                // Style Preferences
                Section {
                    NavigationLink {
                        StylePreferenceView()
                    } label: {
                        Label("风格偏好", systemImage: "sparkles")
                    }

                    NavigationLink {
                        NotificationsView()
                    } label: {
                        Label("通知设置", systemImage: "bell.fill")
                    }
                } header: {
                    Text("个性化设置")
                }

                // Wardrobe Management
                Section {
                    NavigationLink {
                        StatsView()
                    } label: {
                        Label("衣柜统计", systemImage: "chart.bar.fill")
                    }

                    Label("数据导出", systemImage: "square.and.arrow.up")
                } header: {
                    Text("数据管理")
                }

                // About
                Section {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0 (MVP)")
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("关于")
                }

                // Logout
                Section {
                    Button(role: .destructive) {
                        showLogoutAlert = true
                    } label: {
                        HStack {
                            Spacer()
                            Text("退出登录")
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("我的")
            .alert("确认退出", isPresented: $showLogoutAlert) {
                Button("取消", role: .cancel) {}
                Button("退出", role: .destructive) {
                    Task { await auth.signOut() }
                }
            } message: {
                Text("退出后需要重新登录才能使用")
            }
        }
    }
}

// MARK: - Style Preference View

struct StylePreferenceView: View {
    @State private var preferredStyles: Set<String> = ["简约", "商务"]
    @State private var dislikedStyles: Set<String> = []
    @State private var defaultOccasion: Occasion = .commute

    let allStyles = ["简约", "商务", "休闲", "优雅", "甜美", "运动", "复古", "街头", "波西米亚", "学院"]

    var body: some View {
        Form {
            Section {
                Text("选择你喜欢的风格，AI 会据此优化推荐")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("喜欢的风格") {
                styleGrid(allStyles, selected: $preferredStyles, color: .accentColor)
            }

            Section("不喜欢的风格") {
                styleGrid(allStyles, selected: $dislikedStyles, color: .red)
            }

            Section("默认场景") {
                Picker("默认场景", selection: $defaultOccasion) {
                    ForEach(Occasion.allCases, id: \.self) { occasion in
                        Text(occasion.rawValue).tag(occasion)
                    }
                }
            }
        }
        .navigationTitle("风格偏好")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func styleGrid(_ styles: [String], selected: Binding<Set<String>>, color: Color) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 8) {
            ForEach(styles, id: \.self) { style in
                Button {
                    if selected.wrappedValue.contains(style) {
                        selected.wrappedValue.remove(style)
                    } else {
                        selected.wrappedValue.insert(style)
                    }
                } label: {
                    Text(style)
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(
                            selected.wrappedValue.contains(style)
                            ? color.opacity(0.15)
                            : Color(.systemGray6)
                        )
                        .foregroundStyle(
                            selected.wrappedValue.contains(style)
                            ? color
                            : .primary
                        )
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(
                                    selected.wrappedValue.contains(style)
                                    ? color.opacity(0.4)
                                    : .clear,
                                    lineWidth: 1
                                )
                        )
                }
            }
        }
    }
}

// MARK: - Notifications View

struct NotificationsView: View {
    @State private var morningPushEnabled = true
    @State private var morningPushTime = Date()
    @State private var checkInReminderEnabled = false
    @State private var weatherAlertEnabled = true

    var body: some View {
        Form {
            Section {
                Toggle("早间穿搭推送", isOn: $morningPushEnabled)

                if morningPushEnabled {
                    DatePicker("推送时间", selection: $morningPushTime, displayedComponents: .hourAndMinute)
                }
            } header: {
                Text("日常推送")
            } footer: {
                Text("每天在设定时间推送今日穿搭推荐")
            }

            Section {
                Toggle("打卡提醒", isOn: $checkInReminderEnabled)
            } footer: {
                Text("晚间提醒记录今日穿搭")
            }

            Section {
                Toggle("天气变化提醒", isOn: $weatherAlertEnabled)
            } footer: {
                Text("天气骤变时提醒注意穿衣调整")
            }
        }
        .navigationTitle("通知设置")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            let calendar = Calendar.current
            var components = DateComponents()
            components.hour = 8
            components.minute = 0
            morningPushTime = calendar.date(from: components) ?? Date()
        }
    }
}

#Preview {
    ProfileView()
}
