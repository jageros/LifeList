import SwiftData
import SwiftUI

private struct DreamEditorMode: Identifiable {
    let id = UUID()
    var dream: Dream?
}

struct DreamsView: View {
    @Query(sort: \Dream.createdAt, order: .reverse) private var dreams: [Dream]
    @State private var selectedCategory: DreamCategory?
    @State private var selectedStatus: DreamStatus?
    @State private var editorMode: DreamEditorMode?

    private var filteredDreams: [Dream] {
        dreams.filter { dream in
            let matchesCategory = selectedCategory == nil || dream.category == selectedCategory
            let matchesStatus = selectedStatus == nil || dream.status == selectedStatus
            return matchesCategory && matchesStatus
        }
    }

    var body: some View {
        AppScreen {
            ScrollView {
                VStack(spacing: 18) {
                    header
                    filters
                    dreamList
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 96)
            }
        }
        .navigationTitle("清单")
        .safeAreaInset(edge: .bottom) {
            HStack {
                Spacer()
                FloatingAddButton(title: "添加梦想") {
                    editorMode = DreamEditorMode()
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.clear)
        }
        .sheet(item: $editorMode) { mode in
            NavigationStack {
                DreamEditorView(dream: mode.dream)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Dreams")
                .font(.caption.weight(.bold))
                .textCase(.uppercase)
                .foregroundStyle(AppTheme.sky)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Color.white.opacity(0.62), in: Capsule())

            Text("你还想完成哪些事？")
                .font(.largeTitle.bold())
                .foregroundStyle(AppTheme.ink)

            Text("先把它写下来，未来才有机会靠近。")
                .foregroundStyle(AppTheme.secondaryInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var filters: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScrollView(.horizontal) {
                HStack(spacing: 10) {
                    FilterChip(title: "全部", systemImage: "sparkles", isSelected: selectedCategory == nil, tint: AppTheme.sky) {
                        selectedCategory = nil
                    }

                    ForEach(DreamCategory.allCases) { category in
                        FilterChip(title: category.shortTitle, systemImage: category.systemImage, isSelected: selectedCategory == category, tint: category.tint) {
                            selectedCategory = category
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            .scrollIndicators(.hidden)

            ScrollView(.horizontal) {
                HStack(spacing: 10) {
                    FilterChip(title: "全部状态", systemImage: "circle.grid.2x2", isSelected: selectedStatus == nil, tint: AppTheme.mint) {
                        selectedStatus = nil
                    }

                    ForEach(DreamStatus.allCases) { status in
                        FilterChip(title: status.title, systemImage: "circle.fill", isSelected: selectedStatus == status, tint: statusColor(status)) {
                            selectedStatus = status
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            .scrollIndicators(.hidden)
        }
    }

    @ViewBuilder
    private var dreamList: some View {
        if filteredDreams.isEmpty {
            EmptyStateView(
                title: "这里还很安静",
                message: "添加一个梦想。它不必宏大，只要真的重要。",
                systemImage: "sparkles"
            )
        } else {
            LazyVStack(spacing: 12) {
                ForEach(filteredDreams) { dream in
                    NavigationLink {
                        DreamDetailView(dream: dream)
                    } label: {
                        DreamRow(dream: dream)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func statusColor(_ status: DreamStatus) -> Color {
        switch status {
        case .planned: AppTheme.sky
        case .inProgress: AppTheme.mint
        case .completed: AppTheme.lavender
        case .paused: AppTheme.secondaryInk
        }
    }
}

private struct FilterChip: View {
    let title: String
    let systemImage: String
    let isSelected: Bool
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? .white : AppTheme.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(isSelected ? AnyShapeStyle(AppTheme.primaryGradient) : AnyShapeStyle(Color.white.opacity(0.64)), in: Capsule())
                .overlay(Capsule().stroke(isSelected ? Color.white.opacity(0.2) : tint.opacity(0.2), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

private struct DreamRow: View {
    let dream: Dream

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(dream.category.tint.opacity(0.16))
                    .frame(width: 54, height: 54)

                Image(systemName: dream.category.systemImage)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(dream.category.tint)
            }

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    DreamCategoryBadge(category: dream.category)
                    StatusBadge(status: dream.status)
                    Spacer()
                }

                Text(dream.title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)

                if let targetDate = dream.targetDate {
                    Label(targetDate.shortChineseDate, systemImage: "calendar")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryInk)
                }
            }

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.secondaryInk.opacity(0.6))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .lifeCardStyle()
        .overlay(alignment: .leading) {
            Capsule()
                .fill(LinearGradient(colors: [dream.category.tint, AppTheme.sky.opacity(0.58)], startPoint: .top, endPoint: .bottom))
                .frame(width: 4)
                .padding(.vertical, 18)
        }
    }
}

private struct DreamEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let dream: Dream?

    @State private var title: String
    @State private var category: DreamCategory
    @State private var status: DreamStatus
    @State private var hasTargetDate: Bool
    @State private var targetDate: Date
    @State private var note: String

    init(dream: Dream?) {
        self.dream = dream
        _title = State(initialValue: dream?.title ?? "")
        _category = State(initialValue: Self.initialCategory(for: dream))
        _status = State(initialValue: Self.initialStatus(for: dream))
        _hasTargetDate = State(initialValue: dream?.targetDate != nil)
        _targetDate = State(initialValue: dream?.targetDate ?? .now)
        _note = State(initialValue: dream?.note ?? "")
    }

    var body: some View {
        Form {
            Section("梦想") {
                TextField("你想完成什么？", text: $title)

                Picker("分类", selection: $category) {
                    ForEach(DreamCategory.allCases) { category in
                        Label(category.title, systemImage: category.systemImage)
                            .tag(category)
                    }
                }

                Picker("状态", selection: $status) {
                    ForEach(DreamStatus.allCases) { status in
                        Text(status.title).tag(status)
                    }
                }
            }

            Section("时间") {
                Toggle("设置目标日期", isOn: $hasTargetDate)
                if hasTargetDate {
                    DatePicker("目标日期", selection: $targetDate, displayedComponents: .date)
                }
            }

            Section("备注") {
                TextEditor(text: $note)
                    .frame(minHeight: 100)
            }
        }
        .scrollContentBackground(.hidden)
        .background(FreshGradientBackground())
        .navigationTitle(dream == nil ? "添加梦想" : "编辑梦想")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("取消") { dismiss() }
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button("保存") {
                    save()
                }
                .disabled(title.trimmed.isEmpty)
            }
        }
    }

    private static func initialCategory(for dream: Dream?) -> DreamCategory {
        guard let dream else { return .experience }
        return dream.category
    }

    private static func initialStatus(for dream: Dream?) -> DreamStatus {
        guard let dream else { return .planned }
        return dream.status
    }

    private func save() {
        let item = dream ?? Dream(title: title.trimmed)
        item.title = title.trimmed
        item.category = category
        item.status = status
        item.targetDate = hasTargetDate ? targetDate : nil
        item.note = note

        if status == .completed && item.completedAt == nil {
            item.completedAt = .now
        }

        if dream == nil {
            modelContext.insert(item)
        }

        try? modelContext.save()
        dismiss()
    }
}

private struct DreamDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let dream: Dream

    @State private var editorMode: DreamEditorMode?
    @State private var newStepTitle = ""
    @State private var completionNote = ""

    private var sortedSteps: [DreamStep] {
        dream.steps.sorted { $0.createdAt < $1.createdAt }
    }

    var body: some View {
        AppScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    stepSection
                    noteSection
                    actionSection
                }
                .padding(20)
            }
        }
        .navigationTitle("梦想详情")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("编辑") {
                        editorMode = DreamEditorMode(dream: dream)
                    }

                    Button("删除", role: .destructive) {
                        modelContext.delete(dream)
                        dismiss()
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(item: $editorMode) { mode in
            NavigationStack {
                DreamEditorView(dream: mode.dream)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                DreamCategoryBadge(category: dream.category)
                StatusBadge(status: dream.status)
            }

            Text(dream.title)
                .font(.largeTitle.bold())
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)

            if let targetDate = dream.targetDate {
                Label("目标日期：\(targetDate.shortChineseDate)", systemImage: "calendar")
                    .foregroundStyle(AppTheme.secondaryInk)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .lifeCardStyle()
    }

    private var stepSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "小步骤", subtitle: "梦想可以很远，但今天这一步可以很小。")

            HStack {
                TextField("添加一个小步骤", text: $newStepTitle)
                    .textFieldStyle(.roundedBorder)

                Button {
                    addStep()
                } label: {
                    Image(systemName: "plus.circle.fill")
                }
                .disabled(newStepTitle.trimmed.isEmpty)
            }

            if sortedSteps.isEmpty {
                Text("还没有小步骤。")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryInk)
            } else {
                ForEach(sortedSteps) { step in
                    HStack {
                        Button {
                            step.isDone.toggle()
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: step.isDone ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(step.isDone ? AppTheme.softGreen : AppTheme.secondaryInk)

                                Text(step.title)
                                    .foregroundStyle(AppTheme.ink)
                                    .strikethrough(step.isDone, color: AppTheme.secondaryInk)

                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)

                        Button(role: .destructive) {
                            modelContext.delete(step)
                        } label: {
                            Image(systemName: "trash")
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .lifeCardStyle()
    }

    @ViewBuilder
    private var noteSection: some View {
        if !dream.note.trimmed.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                SectionTitle(title: "备注")
                Text(dream.note)
                    .foregroundStyle(AppTheme.secondaryInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .lifeCardStyle()
        }
    }

    private var actionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if dream.status == .completed {
                Text("你完成了一件人生里的重要小事。")
                    .font(.headline)
                    .foregroundStyle(AppTheme.softGreen)

                Button {
                    dream.status = .planned
                    dream.completedAt = nil
                } label: {
                    Label("恢复为想做", systemImage: "arrow.uturn.backward")
                        .font(.headline)
                        .foregroundStyle(AppTheme.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.white.opacity(0.68), in: Capsule())
                }
                .buttonStyle(.plain)
            } else {
                TextEditor(text: $completionNote)
                    .frame(minHeight: 80)
                    .overlay(alignment: .topLeading) {
                        if completionNote.isEmpty {
                            Text("完成后，给这件事留一句话。")
                                .foregroundStyle(.secondary)
                                .padding(.top, 8)
                                .padding(.leading, 5)
                        }
                    }

                Button {
                    dream.status = .completed
                    dream.completedAt = .now
                    dream.completionNote = completionNote
                } label: {
                    Label("标记为已完成", systemImage: "checkmark.seal")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppTheme.primaryGradient, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .lifeCardStyle()
    }

    private func addStep() {
        let step = DreamStep(title: newStepTitle.trimmed, dream: dream)
        modelContext.insert(step)
        dream.steps.append(step)
        newStepTitle = ""
    }
}
