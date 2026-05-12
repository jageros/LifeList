import SwiftData
import SwiftUI

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Dream.createdAt, order: .reverse) private var dreams: [Dream]
    @State private var showsSettings = false
    @State private var visibleHeaderLines = 1
    @State private var focusOffset = 0
    @State private var didAdvanceToday = false
    @State private var stepText = ""

    let profile: UserProfile

    private let headerLines = [
        "今天，是你余生中最年轻的一天。",
        "不用把所有事都完成。",
        "先让一件重要的小事，往前一点。"
    ]

    private var snapshot: LifeSnapshot {
        LifeMetricsCalculator.snapshot(for: profile)
    }

    private var activeDreams: [Dream] {
        dreams
            .filter { $0.status != .completed }
            .sorted { lhs, rhs in
                switch (lhs.targetDate, rhs.targetDate) {
                case let (left?, right?): left < right
                case (.some, .none): true
                case (.none, .some): false
                case (.none, .none): lhs.createdAt > rhs.createdAt
                }
            }
    }

    private var focusDream: Dream? {
        guard !activeDreams.isEmpty else { return nil }
        return activeDreams[focusOffset % activeDreams.count]
    }

    private var metricItems: [(String, String, String, Color)] {
        [
            ("已活天数", "\(snapshot.livedDays.formatted()) 天", "figure.walk", AppTheme.sky),
            ("预计剩余", "\(snapshot.remainingDays.formatted()) 天", "hourglass", AppTheme.mint),
            ("剩余周末", "约 \(snapshot.remainingWeekends.formatted()) 个", "calendar", AppTheme.lavender),
            ("剩余春节", "约 \(snapshot.remainingSpringFestivals) 个", "sparkles", AppTheme.coral),
            ("剩余夏天", "约 \(snapshot.remainingSummers) 个", "sun.max", AppTheme.sky)
        ]
    }

    var body: some View {
        AppScreen {
            ScrollView {
                VStack(spacing: 22) {
                    header
                    LifeProgressRing(progress: snapshot.progress)
                    metricRail
                    todayReminder
                }
                .padding(20)
            }
        }
        .navigationTitle("今日")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showsSettings = true
                } label: {
                    Image(systemName: "gearshape")
                }
                .accessibilityLabel("设置人生刻度")
            }
        }
        .sheet(isPresented: $showsSettings) {
            NavigationStack {
                ProfileSettingsView(profile: profile)
            }
        }
        .sensoryFeedback(.success, trigger: didAdvanceToday)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今日")
                .font(.caption.weight(.bold))
                .textCase(.uppercase)
                .foregroundStyle(AppTheme.sky)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Color.white.opacity(0.62), in: Capsule())

            StoryRevealView(lines: headerLines, visibleCount: $visibleHeaderLines)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var metricRail: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "轻轻看一眼时间", subtitle: "数字只负责提醒，选择还在你手里。")

            GlassPanel {
                VStack(spacing: 0) {
                    ForEach(Array(metricItems.enumerated()), id: \.offset) { index, item in
                        TimeMetricRow(title: item.0, value: item.1, systemImage: item.2, tint: item.3)

                        if index < metricItems.count - 1 {
                            Divider()
                                .overlay(AppTheme.sky.opacity(0.12))
                                .padding(.leading, 48)
                        }
                    }
                }
            }
        }
    }

    private var todayReminder: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle(title: "今日只靠近一件事", subtitle: "不是待办清单，是给未来的一次轻轻靠近。")

            if let focusDream {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 8) {
                        DreamCategoryBadge(category: focusDream.category)
                        StatusBadge(status: focusDream.status)
                    }

                    Text(focusDream.title)
                        .font(.title.bold())
                        .foregroundStyle(AppTheme.ink)
                        .fixedSize(horizontal: false, vertical: true)

                    if let targetDate = focusDream.targetDate {
                        Text("目标日期：\(targetDate.shortChineseDate)")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryInk)
                    }

                    DreamBubbleInput(text: $stepText, placeholder: "写下今天可以推进的一小步", actionTitle: "记录") {
                        addStep(to: focusDream)
                    }

                    HStack(spacing: 10) {
                        Button {
                            withAnimation(.snappy) {
                                focusOffset += 1
                            }
                        } label: {
                            Label("换一个", systemImage: "shuffle")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppTheme.ink)
                                .padding(.horizontal, 15)
                                .padding(.vertical, 12)
                                .background(Color.white.opacity(0.68), in: Capsule())
                        }
                        .buttonStyle(.plain)

                        Button {
                            focusDream.status = .inProgress
                            didAdvanceToday.toggle()
                        } label: {
                            Label("今天推进了", systemImage: "checkmark.circle.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(AppTheme.primaryGradient, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .lifeCardStyle()
            } else {
                EmptyStateView(
                    title: "还没有未来清单",
                    message: "去清单页写下一件想做的事。",
                    systemImage: "plus.circle"
                )
            }
        }
    }

    private func addStep(to dream: Dream) {
        let value = stepText.trimmed
        guard !value.isEmpty else { return }
        let step = DreamStep(title: value, dream: dream)
        modelContext.insert(step)
        dream.steps.append(step)
        dream.status = .inProgress
        stepText = ""
        didAdvanceToday.toggle()
    }
}

private struct TimeMetricRow: View {
    let title: String
    let value: String
    let systemImage: String
    let tint: Color

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(tint.opacity(0.16))
                    .frame(width: 36, height: 36)

                Image(systemName: systemImage)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(tint)
            }

            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.secondaryInk)

            Spacer(minLength: 12)

            Text(value)
                .font(.headline.weight(.semibold))
                .foregroundStyle(AppTheme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .padding(.vertical, 11)
        .contentShape(Rectangle())
    }
}

private struct ProfileSettingsView: View {
    @Environment(\.dismiss) private var dismiss

    let profile: UserProfile

    var body: some View {
        Form {
            Section("人生刻度") {
                DatePicker("生日", selection: Bindable(profile).birthDate, in: ...Date(), displayedComponents: .date)

                Stepper(value: Bindable(profile).expectedLifespanYears, in: 60...120) {
                    Text("预估旅程长度：\(profile.expectedLifespanYears) 岁")
                }
            }

            Section {
                Text("这只是一个刻度，不是答案。你可以随时修改它。")
                    .foregroundStyle(.secondary)
            }
        }
        .scrollContentBackground(.hidden)
        .background(FreshGradientBackground())
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("完成") { dismiss() }
            }
        }
    }
}
