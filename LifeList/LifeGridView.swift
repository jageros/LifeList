import SwiftData
import SwiftUI

private struct GridSelection: Identifiable {
    let id: Int
    let isPast: Bool
    let isCurrent: Bool
    let hasHighlight: Bool
}

private struct GridCellItem: Identifiable {
    let id: Int
    let state: LifeGridCellState
}

private enum LifeGridCellState {
    case walked
    case current
    case future
    case highlight
}

struct LifeGridView: View {
    @Query(sort: \HighlightMoment.date, order: .reverse) private var highlights: [HighlightMoment]
    @State private var selectedUnit: LifeGridUnit
    @State private var selectedCell: GridSelection?
    @State private var gridItems: [GridCellItem] = []
    @State private var showsHighlightEditor = false

    let profile: UserProfile

    init(profile: UserProfile) {
        self.profile = profile
        _selectedUnit = State(initialValue: profile.preferredGridUnit)
    }

    private var snapshot: LifeSnapshot {
        LifeMetricsCalculator.snapshot(for: profile)
    }

    private var totalCount: Int {
        switch selectedUnit {
        case .year: snapshot.totalYears
        case .month: snapshot.totalMonths
        }
    }

    private var elapsedCount: Int {
        switch selectedUnit {
        case .year: snapshot.livedYears
        case .month: snapshot.livedMonths
        }
    }

    private var currentIndex: Int {
        min(max(elapsedCount, 0), max(totalCount - 1, 0))
    }

    private var gridColumns: [GridItem] {
        let minimumWidth: CGFloat = selectedUnit == .year ? 15 : 8
        let maximumWidth: CGFloat = selectedUnit == .year ? 20 : 11

        return [
            GridItem(.adaptive(minimum: minimumWidth, maximum: maximumWidth), spacing: 3)
        ]
    }

    private var gridRowSpacing: CGFloat {
        selectedUnit == .year ? 5 : 3
    }

    private var gridCellHeight: CGFloat {
        selectedUnit == .year ? 12 : 8
    }

    var body: some View {
        AppScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    controls
                    grid
                    highlightSection
                }
                .padding(20)
            }
        }
        .navigationTitle("人生网格")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showsHighlightEditor = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("添加高光时刻")
            }
        }
        .sheet(isPresented: $showsHighlightEditor) {
            NavigationStack {
                HighlightEditorView()
            }
        }
        .sheet(item: $selectedCell) { selection in
            GridSliceSheet(
                index: selection.id,
                unit: selectedUnit,
                isPast: selection.isPast,
                isCurrent: selection.isCurrent,
                hasHighlight: selection.hasHighlight
            )
            .presentationDetents([.height(230)])
            .presentationDragIndicator(.visible)
        }
        .onChange(of: selectedUnit) { _, newValue in
            profile.preferredGridUnit = newValue
            selectedCell = nil
            rebuildGridItems()
        }
        .onChange(of: highlights.map(\.persistentModelID)) {
            rebuildGridItems()
        }
        .onChange(of: profile.expectedLifespanYears) {
            rebuildGridItems()
        }
        .onChange(of: profile.birthDate) {
            rebuildGridItems()
        }
        .onAppear {
            if profile.preferredGridUnit != selectedUnit {
                selectedUnit = profile.preferredGridUnit
            }

            rebuildGridItems()
        }
    }

    private func rebuildGridItems() {
        let highlightedIndexes = Set(highlights.map {
            LifeMetricsCalculator.index(for: $0.date, from: profile.birthDate, unit: selectedUnit)
        })
        let current = currentIndex
        let elapsed = elapsedCount

        gridItems = (0..<totalCount).map { index in
            let state: LifeGridCellState

            if highlightedIndexes.contains(index) {
                state = .highlight
            } else if index == current {
                state = .current
            } else if index < elapsed {
                state = .walked
            } else {
                state = .future
            }

            return GridCellItem(id: index, state: state)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Life Grid")
                .font(.caption.weight(.bold))
                .textCase(.uppercase)
                .foregroundStyle(AppTheme.sky)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Color.white.opacity(0.62), in: Capsule())

            Text("用\(selectedUnit.title)看见人生")
                .font(.largeTitle.bold())
                .foregroundStyle(AppTheme.ink)

            Text(selectedUnit == .year ? "每一个格子，都是一整年的你。" : "每一个格子，都是一个月份里的生活。")
                .foregroundStyle(AppTheme.secondaryInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var controls: some View {
        GlassPanel {
            VStack(spacing: 14) {
                Picker("展示单位", selection: $selectedUnit) {
                    ForEach(LifeGridUnit.allCases) { unit in
                        Text(unit.title).tag(unit)
                    }
                }
                .pickerStyle(.segmented)

                HStack {
                    Label("已走过", systemImage: "square.fill")
                        .foregroundStyle(AppTheme.walked)
                    Spacer()
                    Label("当前", systemImage: "square.fill")
                        .foregroundStyle(AppTheme.mint)
                    Spacer()
                    Label("高光", systemImage: "square.fill")
                        .foregroundStyle(AppTheme.coral)
                }
                .font(.caption)
            }
        }
    }

    private var grid: some View {
        LazyVGrid(columns: gridColumns, spacing: gridRowSpacing) {
            ForEach(gridItems) { item in
                LifeGridCell(
                    state: item.state,
                    isSelected: selectedCell?.id == item.id,
                    height: gridCellHeight
                )
                .onTapGesture {
                    selectedCell = GridSelection(
                        id: item.id,
                        isPast: item.id < elapsedCount,
                        isCurrent: item.id == currentIndex,
                        hasHighlight: item.state == .highlight
                    )
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .lifeCardStyle()
    }

    private var highlightSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "高光时刻", subtitle: "给走过的人生留一点光。")

            if highlights.isEmpty {
                Text("还没有高光时刻。你可以从某个重要月份开始。")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryInk)
            } else {
                ForEach(highlights.prefix(5)) { highlight in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(highlight.title)
                            .font(.headline)
                            .foregroundStyle(AppTheme.ink)
                        Text(highlight.date.shortChineseDate)
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryInk)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 6)
                }
            }
        }
        .lifeCardStyle()
    }
}

private struct LifeGridCell: View {
    let state: LifeGridCellState
    let isSelected: Bool
    let height: CGFloat

    var body: some View {
        let cornerRadius = max(height / 2, 3)

        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(fill)
            .frame(height: height)
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(AppTheme.ink.opacity(0.74), lineWidth: 1.5)
                }
            }
            .contentShape(Rectangle())
            .accessibilityHidden(true)
    }

    private var fill: AnyShapeStyle {
        switch state {
        case .walked: AnyShapeStyle(AppTheme.walked.opacity(0.46))
        case .current: AnyShapeStyle(AppTheme.primaryGradient)
        case .future: AnyShapeStyle(AppTheme.future)
        case .highlight: AnyShapeStyle(LinearGradient(colors: [AppTheme.lavender, AppTheme.coral.opacity(0.82)], startPoint: .topLeading, endPoint: .bottomTrailing))
        }
    }
}

private struct GridSliceSheet: View {
    let index: Int
    let unit: LifeGridUnit
    let isPast: Bool
    let isCurrent: Bool
    let hasHighlight: Bool

    var body: some View {
        AppScreen {
            VStack(alignment: .leading, spacing: 16) {
                Text(unit == .year ? "第 \(index + 1) 年" : "第 \(index + 1) 个月")
                    .font(.largeTitle.bold())
                    .foregroundStyle(AppTheme.ink)

                Text(message)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryInk)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 10) {
                    StatusPill(title: isCurrent ? "正在这里" : (isPast ? "已经走过" : "还未到来"), color: isCurrent ? AppTheme.mint : (isPast ? AppTheme.sky : AppTheme.lavender))
                    if hasHighlight {
                        StatusPill(title: "高光时刻", color: AppTheme.coral)
                    }
                }

                Spacer()
            }
            .padding(24)
        }
    }

    private var message: String {
        if isCurrent {
            return "这就是现在。不要急着越过它，今天可以慢一点，也可以认真一点。"
        }

        if isPast {
            return "这是一段已经走过的人生。它没有消失，只是变成了你。"
        }

        return "这是一段还在等待被填写的时间。也许某个梦想，会住在这里。"
    }
}

private struct StatusPill: View {
    let title: String
    let color: Color

    var body: some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(color.opacity(0.14), in: Capsule())
    }
}

struct HighlightEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var title = ""
    @State private var date = Date()
    @State private var note = ""

    var body: some View {
        Form {
            Section("高光时刻") {
                TextField("例如：开始做余生清单", text: $title)
                DatePicker("日期", selection: $date, displayedComponents: .date)
            }

            Section("备注") {
                TextEditor(text: $note)
                    .frame(minHeight: 100)
            }
        }
        .scrollContentBackground(.hidden)
        .background(FreshGradientBackground())
        .navigationTitle("添加高光")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("取消") { dismiss() }
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button("保存") {
                    modelContext.insert(HighlightMoment(title: title.trimmed, date: date, note: note))
                    try? modelContext.save()
                    dismiss()
                }
                .disabled(title.trimmed.isEmpty)
            }
        }
    }
}
