import Foundation
import WidgetKit

enum LifeListWidgetSnapshotSync {
    static func sync(profile: UserProfile?, dreams: [Dream], now: Date = .now) {
        let snapshot: LifeListWidgetSnapshot

        if let profile, profile.hasCompletedOnboarding {
            let focusDream = focusDream(from: dreams)
            snapshot = LifeListWidgetSnapshot.configured(
                birthDate: profile.birthDate,
                expectedLifespanYears: profile.expectedLifespanYears,
                focusDreamTitle: focusDream?.title,
                focusDreamTargetDate: focusDream?.targetDate,
                now: now
            )
        } else {
            snapshot = .empty
        }

        LifeListWidgetSnapshotStore.save(snapshot)
        WidgetCenter.shared.reloadTimelines(ofKind: LifeListWidgetShared.widgetKind)
    }

    static func syncToken(profile: UserProfile?, dreams: [Dream]) -> String {
        let profileToken: String

        if let profile {
            profileToken = [
                profile.birthDate.timeIntervalSince1970.description,
                profile.expectedLifespanYears.description,
                profile.hasCompletedOnboarding.description
            ].joined(separator: ":")
        } else {
            profileToken = "no-profile"
        }

        let dreamToken = dreams
            .map { dream in
                [
                    dream.title,
                    dream.categoryRawValue,
                    dream.statusRawValue,
                    dream.createdAt.timeIntervalSince1970.description,
                    dream.targetDate?.timeIntervalSince1970.description ?? "no-target",
                    dream.completedAt?.timeIntervalSince1970.description ?? "no-completed"
                ].joined(separator: ":")
            }
            .joined(separator: "|")

        return "\(profileToken)#\(dreamToken)"
    }

    private static func focusDream(from dreams: [Dream]) -> Dream? {
        dreams
            .filter { $0.status != .completed }
            .sorted { lhs, rhs in
                switch (lhs.targetDate, rhs.targetDate) {
                case let (left?, right?):
                    left < right
                case (.some, .none):
                    true
                case (.none, .some):
                    false
                case (.none, .none):
                    lhs.createdAt > rhs.createdAt
                }
            }
            .first
    }
}
