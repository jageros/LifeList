import SwiftData
import SwiftUI

struct RootView: View {
    @Query(sort: \UserProfile.createdAt) private var profiles: [UserProfile]

    var body: some View {
        Group {
            if let profile = profiles.first, profile.hasCompletedOnboarding {
                MainTabView(profile: profile)
            } else {
                OnboardingView(profile: profiles.first)
            }
        }
        .tint(AppTheme.mint)
    }
}

private enum AppTab: String, CaseIterable, Identifiable {
    case today
    case dreams
    case grid
    case review

    var id: String { rawValue }

    var title: String {
        switch self {
        case .today: "今日"
        case .dreams: "清单"
        case .grid: "网格"
        case .review: "回望"
        }
    }

    var systemImage: String {
        switch self {
        case .today: "sun.max"
        case .dreams: "checklist"
        case .grid: "square.grid.3x3"
        case .review: "photo.on.rectangle"
        }
    }
}

struct MainTabView: View {
    let profile: UserProfile

    var body: some View {
        TabView {
            NavigationStack {
                TodayView(profile: profile)
            }
            .tabItem { Label(AppTab.today.title, systemImage: AppTab.today.systemImage) }

            NavigationStack {
                DreamsView()
            }
            .tabItem { Label(AppTab.dreams.title, systemImage: AppTab.dreams.systemImage) }

            NavigationStack {
                LifeGridView(profile: profile)
            }
            .tabItem { Label(AppTab.grid.title, systemImage: AppTab.grid.systemImage) }

            NavigationStack {
                ReviewView()
            }
            .tabItem { Label(AppTab.review.title, systemImage: AppTab.review.systemImage) }
        }
    }
}
