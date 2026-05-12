import SwiftData
import SwiftUI

private struct OnboardingDreamDraft: Identifiable {
    let id = UUID()
    var title: String
    var category: DreamCategory
}

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext

    let profile: UserProfile?

    @State private var page = 0
    @State private var revealedLineCounts: [Int]
    @State private var birthDate = Calendar.current.date(byAdding: .year, value: -28, to: Date()) ?? Date()
    @State private var expectedLifespanYears = 90
    @State private var completedItems: [String] = []
    @State private var completedText = ""
    @State private var dreamDrafts: [OnboardingDreamDraft] = []
    @State private var dreamText = ""
    @State private var selectedCategory: DreamCategory = .experience

    private let completedSuggestions = ["第一次独自旅行", "陪父母旅行", "做成一个项目", "走出一段低谷"]
    private let dreamSuggestions: [(String, DreamCategory)] = [
        ("开车穿越新疆", .place),
        ("看一次极光", .experience),
        ("学会摄影", .skill),
        ("做一个 App", .work)
    ]

    private static let onboardingStoryLines = [
        [
            "你来到这个世界，已经走过一些路。",
            "有些事完成了，有些事还在等你。",
            "余生清单，不是倒计时。",
            "是把真正重要的事，提前看见。"
        ],
        [
            "先告诉我，",
            "你是什么时候来到这个星球的？",
            "这一天之后，世界上多了一个你。"
        ],
        [
            "我们给人生放一条柔软的刻度。",
            "它不是答案，也不是预言。",
            "只是帮你看见，时间大概流到哪里。"
        ],
        [
            "你不是从空白开始的。",
            "截至目前，你已经完成过一些重要的事。",
            "挑几件，先放进这里。"
        ],
        [
            "未来也不是空白。",
            "它等着被你写上名字。",
            "先留下一些真的想做的事。"
        ],
        [
            "今天，是你余生中最年轻的一天。",
            "不用一次完成全部人生。",
            "先靠近一件重要的小事。"
        ]
    ]

    private static var emptyRevealState: [Int] {
        Array(repeating: 0, count: onboardingStoryLines.count)
    }

    init(profile: UserProfile?) {
        self.profile = profile
        _revealedLineCounts = State(initialValue: Self.emptyRevealState)
    }

    private var storyLines: [[String]] {
        Self.onboardingStoryLines
    }

    private var currentPageIsComplete: Bool {
        isPageComplete(at: page)
    }

    var body: some View {
        AppScreen {
            VStack(spacing: 0) {
                TabView(selection: $page) {
                    welcomePage.tag(0)
                    birthDatePage.tag(1)
                    lifespanPage.tag(2)
                    completedPage.tag(3)
                    futureDreamsPage.tag(4)
                    finishPage.tag(5)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                bottomBar
            }
            .padding(.horizontal, 22)
        }
        .onAppear {
            if let profile {
                birthDate = profile.birthDate
                expectedLifespanYears = profile.expectedLifespanYears
            }
        }
        .task(id: page) {
            await autoRevealCurrentPage()
        }
    }

    private var welcomePage: some View {
        OnboardingPage(
            eyebrow: "余生清单",
            lines: storyLines[0],
            visibleLineCount: visibleLineCount(for: 0),
            isComplete: isPageComplete(at: 0)
        ) {
            WelcomeConstellation()
        }
    }

    private var birthDatePage: some View {
        OnboardingPage(
            eyebrow: "来到这里",
            lines: storyLines[1],
            visibleLineCount: visibleLineCount(for: 1),
            isComplete: isPageComplete(at: 1)
        ) {
            GlassPanel {
                VStack(alignment: .leading, spacing: 14) {
                    Label("生日", systemImage: "sparkles")
                        .font(.headline)
                        .foregroundStyle(AppTheme.ink)

                    DatePicker(
                        "生日",
                        selection: $birthDate,
                        in: ...Date(),
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)
                    .labelsHidden()
                    .tint(AppTheme.mint)

                    Text("后面所有人生刻度，都会从这一天轻轻展开。")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryInk)
                }
            }
        }
    }

    private var lifespanPage: some View {
        OnboardingPage(
            eyebrow: "柔软刻度",
            lines: storyLines[2],
            visibleLineCount: visibleLineCount(for: 2),
            isComplete: isPageComplete(at: 2)
        ) {
            GlassPanel {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("\(expectedLifespanYears)")
                            .font(.system(size: 64, weight: .semibold, design: .rounded))
                            .foregroundStyle(AppTheme.ink)
                            .scaleEffect(expectedLifespanYears == 90 ? 1.04 : 1)

                        Text("岁")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(AppTheme.secondaryInk)

                        Spacer()
                    }

                    ZStack {
                        Capsule()
                            .fill(AppTheme.primaryGradient)
                            .frame(height: 12)
                            .opacity(0.42)

                        Slider(
                            value: Binding(
                                get: { Double(expectedLifespanYears) },
                                set: { expectedLifespanYears = Int($0.rounded()) }
                            ),
                            in: 60...120,
                            step: 1
                        )
                        .tint(AppTheme.mint)
                    }

                    HStack {
                        Text("60")
                        Spacer()
                        Text("90")
                        Spacer()
                        Text("120")
                    }
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryInk)
                }
            }
        }
    }

    private var completedPage: some View {
        OnboardingPage(
            eyebrow: "已经走过",
            lines: storyLines[3],
            visibleLineCount: visibleLineCount(for: 3),
            isComplete: isPageComplete(at: 3)
        ) {
            GlassPanel {
                VStack(alignment: .leading, spacing: 14) {
                    chipCloud(
                        items: completedSuggestions,
                        contains: { completedItems.contains($0) },
                        action: { item in
                            guard !completedItems.contains(item) else { return }
                            completedItems.append(item)
                        }
                    )

                    DreamBubbleInput(text: $completedText, placeholder: "写下一件已经完成的事") {
                        addCompletedItem()
                    }

                    selectedTextList(completedItems)
                }
            }
        }
    }

    private var futureDreamsPage: some View {
        OnboardingPage(
            eyebrow: "未来清单",
            lines: storyLines[4],
            visibleLineCount: visibleLineCount(for: 4),
            isComplete: isPageComplete(at: 4)
        ) {
            GlassPanel {
                VStack(alignment: .leading, spacing: 14) {
                    chipCloud(
                        items: dreamSuggestions.map(\.0),
                        contains: { title in dreamDrafts.contains { $0.title == title } },
                        action: { title in
                            guard let suggestion = dreamSuggestions.first(where: { $0.0 == title }) else { return }
                            guard !dreamDrafts.contains(where: { $0.title == title }) else { return }
                            dreamDrafts.append(OnboardingDreamDraft(title: suggestion.0, category: suggestion.1))
                        }
                    )

                    Picker("分类", selection: $selectedCategory) {
                        ForEach(DreamCategory.allCases) { category in
                            Label(category.title, systemImage: category.systemImage).tag(category)
                        }
                    }
                    .pickerStyle(.menu)

                    DreamBubbleInput(text: $dreamText, placeholder: "你还想完成什么？") {
                        addDreamDraft()
                    }

                    selectedTextList(dreamDrafts.map(\.title))
                }
            }
        }
    }

    private var finishPage: some View {
        OnboardingPage(
            eyebrow: "开始",
            lines: storyLines[5],
            visibleLineCount: visibleLineCount(for: 5),
            isComplete: isPageComplete(at: 5)
        ) {
            GlassPanel {
                VStack(spacing: 16) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 48, weight: .light))
                        .foregroundStyle(AppTheme.primaryGradient)

                    Text("把真正重要的事提前。")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(AppTheme.ink)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 16) {
            Button {
                withAnimation(.snappy) {
                    page = max(page - 1, 0)
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)
                    .frame(width: 46, height: 46)
                    .background(Color.white.opacity(0.7), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.86), lineWidth: 1))
            }
            .opacity(page == 0 ? 0 : 1)
            .disabled(page == 0)

            VStack(spacing: 6) {
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.64))
                        Capsule()
                            .fill(AppTheme.primaryGradient)
                            .frame(width: proxy.size.width * CGFloat(page + 1) / 6)
                    }
                }
                .frame(height: 6)

                Text("\(page + 1) / 6")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryInk)
            }

            Button {
                advance()
            } label: {
                Image(systemName: buttonIcon)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 54)
                    .background(AppTheme.primaryGradient, in: Circle())
                    .shadow(color: AppTheme.sky.opacity(0.24), radius: 18, x: 0, y: 10)
            }
            .accessibilityLabel(buttonTitle)
        }
        .padding(.vertical, 18)
    }

    private var buttonTitle: String {
        if !currentPageIsComplete { return "显示全部" }
        return page == 5 ? "进入余生清单" : "继续"
    }

    private var buttonIcon: String {
        if !currentPageIsComplete { return "text.append" }
        return page == 5 ? "checkmark" : "arrow.right"
    }

    private func advance() {
        if !currentPageIsComplete {
            withAnimation(.easeOut(duration: 0.9)) {
                revealAllLines(on: page)
            }
            return
        }

        if page == 5 {
            finishOnboarding()
        } else {
            withAnimation(.snappy) {
                page += 1
            }
        }
    }

    private func isPageComplete(at index: Int) -> Bool {
        guard storyLines.indices.contains(index),
              revealedLineCounts.indices.contains(index) else {
            return false
        }

        return revealedLineCounts[index] >= storyLines[index].count
    }

    private func visibleLineCount(for index: Int) -> Int {
        guard storyLines.indices.contains(index),
              revealedLineCounts.indices.contains(index) else {
            return 0
        }

        return min(revealedLineCounts[index], storyLines[index].count)
    }

    private func revealAllLines(on pageIndex: Int) {
        guard storyLines.indices.contains(pageIndex),
              revealedLineCounts.indices.contains(pageIndex) else {
            return
        }

        revealedLineCounts[pageIndex] = storyLines[pageIndex].count
    }

    @MainActor
    private func autoRevealCurrentPage() async {
        let pageIndex = page
        guard storyLines.indices.contains(pageIndex),
              revealedLineCounts.indices.contains(pageIndex) else {
            return
        }

        let lines = storyLines[pageIndex]
        guard !isPageComplete(at: pageIndex) else { return }

        do {
            try await Task.sleep(for: .milliseconds(600))

            while !Task.isCancelled,
                  page == pageIndex,
                  revealedLineCounts.indices.contains(pageIndex),
                  revealedLineCounts[pageIndex] < lines.count {
                withAnimation(.easeOut(duration: 0.9)) {
                    revealedLineCounts[pageIndex] += 1
                }

                guard revealedLineCounts[pageIndex] < lines.count else { break }
                try await Task.sleep(for: .milliseconds(1_350))
            }
        } catch {
            return
        }
    }

    private func addCompletedItem() {
        let value = completedText.trimmed
        guard !value.isEmpty, !completedItems.contains(value) else { return }
        completedItems.append(value)
        completedText = ""
    }

    private func addDreamDraft() {
        let value = dreamText.trimmed
        guard !value.isEmpty, !dreamDrafts.contains(where: { $0.title == value }) else { return }
        dreamDrafts.append(OnboardingDreamDraft(title: value, category: selectedCategory))
        dreamText = ""
    }

    private func chipCloud(items: [String], contains: @escaping (String) -> Bool, action: @escaping (String) -> Void) -> some View {
        FlowLayout(spacing: 8) {
            ForEach(items, id: \.self) { item in
                Button {
                    action(item)
                } label: {
                    Text(item)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(contains(item) ? .white : AppTheme.ink)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 9)
                        .background(contains(item) ? AnyShapeStyle(AppTheme.primaryGradient) : AnyShapeStyle(Color.white.opacity(0.72)), in: Capsule())
                        .overlay(Capsule().stroke(.white.opacity(0.8), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func selectedTextList(_ items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(items, id: \.self) { item in
                Label(item, systemImage: "checkmark.circle.fill")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryInk)
            }
        }
    }

    private func finishOnboarding() {
        addCompletedItem()
        addDreamDraft()

        let userProfile = profile ?? UserProfile(birthDate: birthDate)
        userProfile.birthDate = birthDate
        userProfile.expectedLifespanYears = expectedLifespanYears
        userProfile.hasCompletedOnboarding = true

        if profile == nil {
            modelContext.insert(userProfile)
        }

        for title in completedItems.map(\.trimmed) where !title.isEmpty {
            let dream = Dream(
                title: title,
                category: .experience,
                status: .completed,
                completedAt: .now,
                completionNote: "这是已经走过的人生。"
            )
            modelContext.insert(dream)
        }

        for draft in dreamDrafts where !draft.title.trimmed.isEmpty {
            modelContext.insert(Dream(title: draft.title.trimmed, category: draft.category))
        }

        try? modelContext.save()
    }
}

private struct OnboardingPage<Content: View>: View {
    let eyebrow: String
    let lines: [String]
    let visibleLineCount: Int
    let isComplete: Bool
    let content: Content

    init(
        eyebrow: String,
        lines: [String],
        visibleLineCount: Int,
        isComplete: Bool,
        @ViewBuilder content: () -> Content
    ) {
        self.eyebrow = eyebrow
        self.lines = lines
        self.visibleLineCount = visibleLineCount
        self.isComplete = isComplete
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                Spacer(minLength: 38)

                Text(eyebrow)
                    .font(.caption.weight(.bold))
                    .textCase(.uppercase)
                    .foregroundStyle(AppTheme.sky)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Color.white.opacity(0.6), in: Capsule())

                FloatingStoryRevealView(lines: lines, visibleLineCount: visibleLineCount)

                if isComplete {
                    content
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                Spacer(minLength: 24)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .animation(.spring(response: 0.5, dampingFraction: 0.86), value: isComplete)
        }
        .scrollIndicators(.hidden)
    }
}

private struct FloatingStoryRevealView: View {
    let lines: [String]
    let visibleLineCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 19) {
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                Text(line)
                    .font(.system(size: 27, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppTheme.ink)
                    .opacity(index < visibleLineCount ? 1 : 0)
                    .offset(y: index < visibleLineCount ? 0 : 12)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityHidden(index >= visibleLineCount)
            }
        }
        .padding(.top, 6)
        .frame(maxWidth: .infinity, minHeight: 178, alignment: .topLeading)
        .animation(.easeOut(duration: 0.9), value: visibleLineCount)
    }
}

private struct WelcomeConstellation: View {
    var body: some View {
        GlassPanel {
            ZStack {
                ForEach(0..<20, id: \.self) { index in
                    Circle()
                        .fill(dotColor(for: index))
                        .frame(width: CGFloat([6, 8, 10, 12][index % 4]), height: CGFloat([6, 8, 10, 12][index % 4]))
                        .offset(x: xOffset(for: index), y: yOffset(for: index))
                        .opacity(0.74)
                }

                VStack(spacing: 12) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 42, weight: .light))
                        .foregroundStyle(AppTheme.primaryGradient)

                    Text("看见剩下的时间，也看见你还想完成的人生。")
                        .font(.headline)
                        .foregroundStyle(AppTheme.ink)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 42)
            }
            .frame(maxWidth: .infinity, minHeight: 210)
        }
    }

    private func dotColor(for index: Int) -> Color {
        [AppTheme.mint, AppTheme.sky, AppTheme.lavender, AppTheme.coral][index % 4]
    }

    private func xOffset(for index: Int) -> CGFloat {
        let values: [CGFloat] = [-134, -92, -44, 18, 76, 126, -116, -62, 52, 108]
        return values[index % values.count]
    }

    private func yOffset(for index: Int) -> CGFloat {
        let values: [CGFloat] = [-72, -42, -86, -54, -22, -72, 44, 78, 62, 28]
        return values[index % values.count]
    }
}

private extension Array {
    subscript(safe index: Int, default defaultValue: Element) -> Element {
        indices.contains(index) ? self[index] : defaultValue
    }
}
