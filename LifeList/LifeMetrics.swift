import Foundation

struct LifeSnapshot {
    let birthDate: Date
    let expectedLifespanYears: Int
    let endDate: Date
    let livedDays: Int
    let remainingDays: Int
    let totalDays: Int
    let progress: Double
    let remainingWeekends: Int
    let remainingSpringFestivals: Int
    let remainingSummers: Int
    let totalYears: Int
    let livedYears: Int
    let totalMonths: Int
    let livedMonths: Int
}

enum LifeMetricsCalculator {
    static func snapshot(
        birthDate: Date,
        expectedLifespanYears: Int,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> LifeSnapshot {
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

        let totalYears = safeYears
        let livedYears = min(max(calendar.dateComponents([.year], from: start, to: today).year ?? 0, 0), totalYears)
        let totalMonths = max(safeYears * 12, 1)
        let livedMonths = min(max(calendar.dateComponents([.month], from: start, to: today).month ?? 0, 0), totalMonths)

        return LifeSnapshot(
            birthDate: start,
            expectedLifespanYears: safeYears,
            endDate: end,
            livedDays: livedDays,
            remainingDays: remainingDays,
            totalDays: totalDays,
            progress: progress,
            remainingWeekends: max(Int(ceil(Double(remainingDays) / 7.0)), 0),
            remainingSpringFestivals: remainingYearsApproximation,
            remainingSummers: remainingYearsApproximation,
            totalYears: totalYears,
            livedYears: livedYears,
            totalMonths: totalMonths,
            livedMonths: livedMonths
        )
    }

    static func snapshot(for profile: UserProfile, now: Date = .now, calendar: Calendar = .current) -> LifeSnapshot {
        snapshot(
            birthDate: profile.birthDate,
            expectedLifespanYears: profile.expectedLifespanYears,
            now: now,
            calendar: calendar
        )
    }

    static func index(for date: Date, from birthDate: Date, unit: LifeGridUnit, calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: birthDate)
        let target = calendar.startOfDay(for: date)

        switch unit {
        case .year:
            return max(calendar.dateComponents([.year], from: start, to: target).year ?? 0, 0)
        case .month:
            return max(calendar.dateComponents([.month], from: start, to: target).month ?? 0, 0)
        }
    }

    private static func days(from start: Date, to end: Date, calendar: Calendar) -> Int {
        calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }
}

extension Date {
    var shortChineseDate: String {
        formatted(.dateTime.year().month().day())
    }
}

extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
