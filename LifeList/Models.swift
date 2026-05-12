import Foundation
import SwiftData
import SwiftUI

enum DreamCategory: String, CaseIterable, Codable, Identifiable {
    case place
    case skill
    case work
    case person
    case habit
    case experience

    var id: String { rawValue }

    var title: String {
        switch self {
        case .place: "想去的地方"
        case .skill: "想学的技能"
        case .work: "想完成的作品"
        case .person: "想见的人"
        case .habit: "想改变的习惯"
        case .experience: "想拥有的体验"
        }
    }

    var shortTitle: String {
        switch self {
        case .place: "地方"
        case .skill: "技能"
        case .work: "作品"
        case .person: "想见的人"
        case .habit: "习惯"
        case .experience: "体验"
        }
    }

    var systemImage: String {
        switch self {
        case .place: "map"
        case .skill: "book"
        case .work: "hammer"
        case .person: "person.2"
        case .habit: "leaf"
        case .experience: "sparkles"
        }
    }

    var tint: Color {
        switch self {
        case .place: AppTheme.quietBlue
        case .skill: AppTheme.softGreen
        case .work: AppTheme.mint
        case .person: AppTheme.duskPurple
        case .habit: AppTheme.softGreen
        case .experience: AppTheme.clay
        }
    }
}

enum DreamStatus: String, CaseIterable, Codable, Identifiable {
    case planned
    case inProgress
    case completed
    case paused

    var id: String { rawValue }

    var title: String {
        switch self {
        case .planned: "想做"
        case .inProgress: "正在做"
        case .completed: "已完成"
        case .paused: "暂时搁置"
        }
    }
}

enum LifeGridUnit: String, CaseIterable, Codable, Identifiable {
    case year
    case month

    var id: String { rawValue }

    var title: String {
        switch self {
        case .year: "年"
        case .month: "月"
        }
    }
}

@Model
final class UserProfile {
    var birthDate: Date
    var expectedLifespanYears: Int
    var hasCompletedOnboarding: Bool
    var preferredGridUnitRawValue: String
    var createdAt: Date

    init(
        birthDate: Date,
        expectedLifespanYears: Int = 90,
        hasCompletedOnboarding: Bool = false,
        preferredGridUnit: LifeGridUnit = .year,
        createdAt: Date = .now
    ) {
        self.birthDate = birthDate
        self.expectedLifespanYears = expectedLifespanYears
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.preferredGridUnitRawValue = preferredGridUnit.rawValue
        self.createdAt = createdAt
    }

    var preferredGridUnit: LifeGridUnit {
        get {
            guard let unit = LifeGridUnit(rawValue: preferredGridUnitRawValue) else {
                preconditionFailure("Invalid LifeGridUnit raw value: \(preferredGridUnitRawValue)")
            }

            return unit
        }
        set { preferredGridUnitRawValue = newValue.rawValue }
    }
}

@Model
final class Dream {
    var title: String
    var categoryRawValue: String
    var statusRawValue: String
    var createdAt: Date
    var targetDate: Date?
    var completedAt: Date?
    var note: String
    var completionNote: String

    @Relationship(deleteRule: .cascade, inverse: \DreamStep.dream)
    var steps: [DreamStep] = []

    init(
        title: String,
        category: DreamCategory = .experience,
        status: DreamStatus = .planned,
        createdAt: Date = .now,
        targetDate: Date? = nil,
        completedAt: Date? = nil,
        note: String = "",
        completionNote: String = ""
    ) {
        self.title = title
        self.categoryRawValue = category.rawValue
        self.statusRawValue = status.rawValue
        self.createdAt = createdAt
        self.targetDate = targetDate
        self.completedAt = completedAt
        self.note = note
        self.completionNote = completionNote
    }

    var category: DreamCategory {
        get {
            guard let category = DreamCategory(rawValue: categoryRawValue) else {
                preconditionFailure("Invalid DreamCategory raw value: \(categoryRawValue)")
            }

            return category
        }
        set { categoryRawValue = newValue.rawValue }
    }

    var status: DreamStatus {
        get {
            guard let status = DreamStatus(rawValue: statusRawValue) else {
                preconditionFailure("Invalid DreamStatus raw value: \(statusRawValue)")
            }

            return status
        }
        set { statusRawValue = newValue.rawValue }
    }
}

@Model
final class DreamStep {
    var title: String
    var isDone: Bool
    var createdAt: Date
    var dream: Dream?

    init(title: String, isDone: Bool = false, createdAt: Date = .now, dream: Dream? = nil) {
        self.title = title
        self.isDone = isDone
        self.createdAt = createdAt
        self.dream = dream
    }
}

@Model
final class HighlightMoment {
    var title: String
    var date: Date
    var note: String
    var createdAt: Date

    init(title: String, date: Date = .now, note: String = "", createdAt: Date = .now) {
        self.title = title
        self.date = date
        self.note = note
        self.createdAt = createdAt
    }
}
