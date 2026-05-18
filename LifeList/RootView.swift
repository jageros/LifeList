import SwiftData
import SwiftUI

struct RootView: View {
    @Query(sort: \UserProfile.createdAt) private var profiles: [UserProfile]
    @Query(sort: \Dream.createdAt, order: .reverse) private var dreams: [Dream]
    @State private var hasShownOnboardingThisLaunch = false
    @State private var dailyWelcomeDismissed = false
    @State private var dailyWelcomeSentence = DailyWelcomeCopy.randomSentence()

    private var shouldPresentDailyWelcome: Bool {
        !hasShownOnboardingThisLaunch && !dailyWelcomeDismissed
    }

    var body: some View {
        Group {
            if let profile = profiles.first, profile.hasCompletedOnboarding {
                ZStack {
                    MainTabView(profile: profile)
                        .opacity(shouldPresentDailyWelcome ? 0 : 1)
                        .allowsHitTesting(!shouldPresentDailyWelcome)

                    if shouldPresentDailyWelcome {
                        DailyWelcomeView(sentence: dailyWelcomeSentence) {
                            withAnimation(.easeInOut(duration: 0.55)) {
                                dailyWelcomeDismissed = true
                            }
                        }
                        .transition(.opacity.combined(with: .scale(scale: 0.98)))
                    }
                }
            } else {
                OnboardingView(profile: profiles.first)
                    .onAppear {
                        hasShownOnboardingThisLaunch = true
                    }
            }
        }
        .tint(AppTheme.mint)
        .task(id: widgetSyncToken) {
            LifeListWidgetSnapshotSync.sync(profile: profiles.first, dreams: dreams)
        }
    }

    private var widgetSyncToken: String {
        LifeListWidgetSnapshotSync.syncToken(profile: profiles.first, dreams: dreams)
    }
}

private enum DailyWelcomeCopy {
    static let sentences = [
        "今天，也可以只靠近一件重要的小事。",
        "有些远方，不急着抵达，但值得记得。",
        "愿你把时间，花在真正会发光的地方。",
        "新的一天，不必盛大，只要真实。",
        "把脚步放轻一点，生活也会慢慢回答你。",
        "还有一些梦，正在未来安静地等你。",
        "愿今天的你，比昨天更靠近自己一点。",
        "时间没有催你，它只是陪你往前走。"
    ]

    static func randomSentence() -> String {
        sentences.randomElement() ?? "今天，是你余生中最年轻的一天。"
    }
}

private struct DailyWelcomeView: View {
    let sentence: String
    let onContinue: () -> Void

    @State private var isVisible = false
    @State private var isLeaving = false

    var body: some View {
        AppScreen {
            GeometryReader { proxy in
                ZStack(alignment: .bottomTrailing) {
                    storyCopy(maxWidth: min(proxy.size.width * 0.76, 340))
                        .padding(.leading, 32)
                        .padding(.top, max(CGFloat(96), proxy.size.height * 0.24))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

                    Button {
                        continueIntoApp()
                    } label: {
                        HStack(spacing: 7) {
                            Text("进入")
                            Image(systemName: "arrow.right")
                                .font(.caption.weight(.semibold))
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.ink.opacity(0.62))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 11)
                        .background(.ultraThinMaterial, in: Capsule())
                        .background(Color.white.opacity(0.32), in: Capsule())
                        .overlay(Capsule().stroke(Color.white.opacity(0.72), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .opacity(isVisible ? 0.82 : 0)
                    .padding(.trailing, 26)
                    .padding(.bottom, 28)
                }
                .opacity(isLeaving ? 0 : 1)
            }
        }
        .task {
            withAnimation(.easeOut(duration: 1.05)) {
                isVisible = true
            }

            do {
                try await Task.sleep(for: .milliseconds(2_400))
                guard !Task.isCancelled else { return }
                continueIntoApp()
            } catch {
                return
            }
        }
    }

    private func storyCopy(maxWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("今天")
                .font(.caption.weight(.bold))
                .tracking(3)
                .foregroundStyle(AppTheme.sky.opacity(0.86))
                .opacity(isVisible ? 1 : 0)
                .offset(y: isVisible ? 0 : 10)

            Text(sentence)
                .font(.system(size: 31, weight: .semibold, design: .rounded))
                .foregroundStyle(AppTheme.ink)
                .multilineTextAlignment(.leading)
                .lineSpacing(9)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(isVisible ? 1 : 0)
                .offset(y: isVisible ? 0 : 16)

            VStack(alignment: .leading, spacing: 10) {
                RoundedRectangle(cornerRadius: 1, style: .continuous)
                    .fill(AppTheme.sky.opacity(0.28))
                    .frame(width: 54, height: 2)

                Text("慢慢来")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryInk.opacity(0.72))
            }
            .padding(.top, 5)
            .opacity(isVisible ? 1 : 0)
            .offset(y: isVisible ? 0 : 10)
        }
        .frame(width: maxWidth, alignment: .leading)
    }

    private func continueIntoApp() {
        guard !isLeaving else { return }
        isLeaving = true
        onContinue()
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
