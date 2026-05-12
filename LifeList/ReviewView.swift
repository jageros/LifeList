import SwiftData
import SwiftUI

private struct ReviewTimelineItem: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let date: Date
    let systemImage: String
    let tint: Color
}

struct ReviewView: View {
    @Query(sort: \Dream.completedAt, order: .reverse) private var dreams: [Dream]
    @Query(sort: \HighlightMoment.date, order: .reverse) private var highlights: [HighlightMoment]
    @State private var showsHighlightEditor = false

    private var completedDreams: [Dream] {
        dreams.filter { $0.status == .completed }
    }

    private var currentYearCompletedDreams: [Dream] {
        let year = Calendar.current.component(.year, from: .now)
        return completedDreams.filter { dream in
            guard let completedAt = dream.completedAt else { return false }
            return Calendar.current.component(.year, from: completedAt) == year
        }
    }

    private var timelineItems: [ReviewTimelineItem] {
        let dreamItems = completedDreams.compactMap { dream -> ReviewTimelineItem? in
            guard let completedAt = dream.completedAt else { return nil }
            return ReviewTimelineItem(
                id: "dream-\(dream.persistentModelID)",
                title: dream.title,
                subtitle: dream.completionNote.trimmed.isEmpty ? "完成了一件重要的小事" : dream.completionNote,
                date: completedAt,
                systemImage: dream.category.systemImage,
                tint: dream.category.tint
            )
        }

        let highlightItems = highlights.map { highlight in
            ReviewTimelineItem(
                id: "highlight-\(highlight.persistentModelID)",
                title: highlight.title,
                subtitle: highlight.note.trimmed.isEmpty ? "一个值得被点亮的月份" : highlight.note,
                date: highlight.date,
                systemImage: "sparkles",
                tint: AppTheme.coral
            )
        }

        return (dreamItems + highlightItems).sorted { $0.date > $1.date }
    }

    var body: some View {
        AppScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    yearSummary
                    timeline
                }
                .padding(20)
            }
        }
        .navigationTitle("回望")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            HStack {
                Spacer()
                FloatingAddButton(title: "添加高光") {
                    showsHighlightEditor = true
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
        }
        .sheet(isPresented: $showsHighlightEditor) {
            NavigationStack {
                HighlightEditorView()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Memory")
                .font(.caption.weight(.bold))
                .textCase(.uppercase)
                .foregroundStyle(AppTheme.sky)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Color.white.opacity(0.62), in: Capsule())

            Text("你不是从空白开始的。")
                .font(.largeTitle.bold())
                .foregroundStyle(AppTheme.ink)

            Text("那些完成过的事，会在这里慢慢发光。")
                .foregroundStyle(AppTheme.secondaryInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var yearSummary: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("今年的回望")
                        .font(.title2.bold())
                        .foregroundStyle(AppTheme.ink)

                    Text("像写给自己的年末信，不是绩效报告。")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryInk)
                }

                Spacer()

                Image(systemName: "paperplane.fill")
                    .font(.title2)
                    .foregroundStyle(AppTheme.sky)
            }

            HStack(spacing: 12) {
                MetricCapsule(title: "今年完成", value: "\(currentYearCompletedDreams.count) 件", systemImage: "checkmark.seal", tint: AppTheme.mint)
                MetricCapsule(title: "高光时刻", value: "\(highlights.count) 个", systemImage: "sparkles", tint: AppTheme.coral)
            }
        }
        .padding(18)
        .background(AppTheme.softGradient, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(.white.opacity(0.8), lineWidth: 1))
        .shadow(color: AppTheme.shadow, radius: 24, x: 0, y: 14)
    }

    @ViewBuilder
    private var timeline: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle(title: "时间流", subtitle: "完成和高光，都放在同一条人生线上。")

            if timelineItems.isEmpty {
                EmptyStateView(
                    title: "还没有光点",
                    message: "完成一个梦想，或者记录一个高光月份。",
                    systemImage: "sparkles"
                )
            } else {
                VStack(spacing: 20) {
                    ForEach(timelineItems) { item in
                        TimelineRow(item: item)
                    }
                }
            }
        }
        .padding(.bottom, 88)
    }
}

private struct TimelineRow: View {
    let item: ReviewTimelineItem

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            dateColumn
            markerColumn

            VStack(alignment: .leading, spacing: 8) {
                Text(item.title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)

                Text(item.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color.white.opacity(0.62), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.82), lineWidth: 1))
            .layoutPriority(1)
        }
    }

    private var dateColumn: some View {
        VStack(alignment: .trailing, spacing: 4) {
            Text(yearText)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AppTheme.secondaryInk.opacity(0.72))
                .lineLimit(1)

            Text(monthDayText)
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.ink.opacity(0.82))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(width: 62, alignment: .trailing)
        .padding(.top, 8)
    }

    private var markerColumn: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(item.tint.opacity(0.16))
                    .frame(width: 40, height: 40)

                Image(systemName: item.systemImage)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(item.tint)
            }

            Rectangle()
                .fill(item.tint.opacity(0.14))
                .frame(width: 2, height: 58)
        }
    }

    private var yearText: String {
        String(Calendar.current.component(.year, from: item.date))
    }

    private var monthDayText: String {
        let components = Calendar.current.dateComponents([.month, .day], from: item.date)
        return "\(components.month ?? 1)月\(components.day ?? 1)日"
    }
}
