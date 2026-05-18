import Foundation

enum LifeListWidgetShared {
    static let appGroupIdentifier = "group.com.jager.LifeList"
    static let snapshotKey = "lifeList.widget.snapshot.v1"
    static let widgetKind = "LifeListWidget"
}

struct LifeListWidgetSnapshot: Codable, Equatable {
    let isConfigured: Bool
    let generatedAt: Date
    let birthDate: Date
    let expectedLifespanYears: Int
    let livedDays: Int
    let remainingDays: Int
    let totalDays: Int
    let progress: Double
    let remainingWeekends: Int
    let remainingSpringFestivals: Int
    let remainingSummers: Int
    let focusDreamTitle: String?
    let focusDreamTargetDate: Date?
    let reminder: String

    var progressPercentText: String {
        "\(Int((progress * 100).rounded()))%"
    }

    var hasFocusDream: Bool {
        guard let focusDreamTitle else { return false }
        return !focusDreamTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func configured(
        birthDate: Date,
        expectedLifespanYears: Int,
        focusDreamTitle: String?,
        focusDreamTargetDate: Date?,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> LifeListWidgetSnapshot {
        let metrics = LifeListWidgetMetrics.snapshot(
            birthDate: birthDate,
            expectedLifespanYears: expectedLifespanYears,
            now: now,
            calendar: calendar
        )

        return LifeListWidgetSnapshot(
            isConfigured: true,
            generatedAt: now,
            birthDate: metrics.birthDate,
            expectedLifespanYears: metrics.expectedLifespanYears,
            livedDays: metrics.livedDays,
            remainingDays: metrics.remainingDays,
            totalDays: metrics.totalDays,
            progress: metrics.progress,
            remainingWeekends: metrics.remainingWeekends,
            remainingSpringFestivals: metrics.remainingSpringFestivals,
            remainingSummers: metrics.remainingSummers,
            focusDreamTitle: focusDreamTitle?.trimmingCharacters(in: .whitespacesAndNewlines),
            focusDreamTargetDate: focusDreamTargetDate,
            reminder: LifeListWidgetReminder.message(for: now, calendar: calendar)
        )
    }

    func refreshed(at date: Date = .now, calendar: Calendar = .current) -> LifeListWidgetSnapshot {
        guard isConfigured else { return self }

        return LifeListWidgetSnapshot.configured(
            birthDate: birthDate,
            expectedLifespanYears: expectedLifespanYears,
            focusDreamTitle: focusDreamTitle,
            focusDreamTargetDate: focusDreamTargetDate,
            now: date,
            calendar: calendar
        )
    }

    static let empty = LifeListWidgetSnapshot(
        isConfigured: false,
        generatedAt: .now,
        birthDate: .now,
        expectedLifespanYears: 90,
        livedDays: 0,
        remainingDays: 0,
        totalDays: 1,
        progress: 0,
        remainingWeekends: 0,
        remainingSpringFestivals: 0,
        remainingSummers: 0,
        focusDreamTitle: nil,
        focusDreamTargetDate: nil,
        reminder: "打开余生清单，先放下一条柔软的人生刻度。"
    )

    static let preview = LifeListWidgetSnapshot.configured(
        birthDate: Calendar.current.date(byAdding: .year, value: -32, to: .now) ?? .now,
        expectedLifespanYears: 90,
        focusDreamTitle: "去一次冰岛，看一场极光",
        focusDreamTargetDate: Calendar.current.date(byAdding: .day, value: 128, to: .now)
    )
}

enum LifeListWidgetSnapshotStore {
    static func load() -> LifeListWidgetSnapshot? {
        guard let defaults else { return nil }
        guard let data = defaults.data(forKey: LifeListWidgetShared.snapshotKey) else {
            return nil
        }

        return try? JSONDecoder().decode(LifeListWidgetSnapshot.self, from: data)
    }

    static func save(_ snapshot: LifeListWidgetSnapshot) {
        guard let defaults else { return }
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: LifeListWidgetShared.snapshotKey)
    }

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: LifeListWidgetShared.appGroupIdentifier)
    }
}

private struct LifeListWidgetMetricSnapshot {
    let birthDate: Date
    let expectedLifespanYears: Int
    let livedDays: Int
    let remainingDays: Int
    let totalDays: Int
    let progress: Double
    let remainingWeekends: Int
    let remainingSpringFestivals: Int
    let remainingSummers: Int
}

private enum LifeListWidgetMetrics {
    static func snapshot(
        birthDate: Date,
        expectedLifespanYears: Int,
        now: Date,
        calendar: Calendar
    ) -> LifeListWidgetMetricSnapshot {
        let safeYears = max(expectedLifespanYears, 1)
        let start = calendar.startOfDay(for: birthDate)
        let today = calendar.startOfDay(for: now)
        let end = calendar.date(byAdding: .year, value: safeYears, to: start) ?? today

        let totalDays = max(days(from: start, to: end, calendar: calendar), 1)
        let rawLivedDays = days(from: start, to: min(today, end), calendar: calendar)
        let livedDays = min(max(rawLivedDays, 0), totalDays)
        let remainingDays = max(totalDays - livedDays, 0)
        let progress = min(max(Double(livedDays) / Double(totalDays), 0), 1)
        let remainingYearsApproximation = max(Int(ceil(Double(remainingDays) / 365.2425)), 0)

        return LifeListWidgetMetricSnapshot(
            birthDate: start,
            expectedLifespanYears: safeYears,
            livedDays: livedDays,
            remainingDays: remainingDays,
            totalDays: totalDays,
            progress: progress,
            remainingWeekends: max(Int(ceil(Double(remainingDays) / 7.0)), 0),
            remainingSpringFestivals: remainingYearsApproximation,
            remainingSummers: remainingYearsApproximation
        )
    }

    private static func days(from start: Date, to end: Date, calendar: Calendar) -> Int {
        calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }
}

private enum LifeListWidgetReminder {
    private static let messages = [
        "今天，是你余生中最年轻的一天。",
        "把真正重要的事提前。",
        "慢一点，也是在往前走。",
        "让一件小事，替未来发一点光。",
        "不用盛大，只要更靠近自己一点。",
        "时间没有催你，它只是陪你往前走。"
    ]

    static func message(for date: Date, calendar: Calendar) -> String {
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        return messages[abs(day) % messages.count]
    }
}
