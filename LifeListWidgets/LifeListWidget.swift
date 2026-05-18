import SwiftUI
import WidgetKit

struct LifeListWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: LifeListWidgetShared.widgetKind, provider: LifeListWidgetProvider()) { entry in
            LifeListWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    LifeListWidgetBackground()
                }
        }
        .configurationDisplayName("余生清单")
        .description("轻轻看一眼时间，记得今天想靠近的事。")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct LifeListWidgetEntry: TimelineEntry {
    let date: Date
    let snapshot: LifeListWidgetSnapshot
}

struct LifeListWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> LifeListWidgetEntry {
        LifeListWidgetEntry(date: .now, snapshot: .preview)
    }

    func getSnapshot(in context: Context, completion: @escaping (LifeListWidgetEntry) -> Void) {
        let snapshot = LifeListWidgetSnapshotStore.load()?.refreshed() ?? .empty
        completion(LifeListWidgetEntry(date: .now, snapshot: snapshot))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LifeListWidgetEntry>) -> Void) {
        let now = Date()
        let snapshot = LifeListWidgetSnapshotStore.load()?.refreshed(at: now) ?? .empty
        let entry = LifeListWidgetEntry(date: now, snapshot: snapshot)
        let nextUpdate = Calendar.current.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 3),
            matchingPolicy: .nextTime
        ) ?? now.addingTimeInterval(60 * 60)

        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

private struct LifeListWidgetView: View {
    @Environment(\.widgetFamily) private var family

    let entry: LifeListWidgetEntry

    var body: some View {
        if entry.snapshot.isConfigured {
            configuredContent
        } else {
            EmptyWidgetContent()
        }
    }

    @ViewBuilder
    private var configuredContent: some View {
        switch family {
        case .systemSmall:
            SmallLifeWidget(snapshot: entry.snapshot)
        case .systemMedium:
            MediumLifeWidget(snapshot: entry.snapshot)
        case .systemLarge:
            LargeLifeWidget(snapshot: entry.snapshot)
        default:
            MediumLifeWidget(snapshot: entry.snapshot)
        }
    }
}

private struct SmallLifeWidget: View {
    let snapshot: LifeListWidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("余生")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(LifeListWidgetTheme.sky)

                Spacer()

                Image(systemName: "sparkles")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(LifeListWidgetTheme.mint)
            }

            Spacer(minLength: 4)

            ProgressNumber(snapshot: snapshot, size: 39)

            Text("已走过")
                .font(.caption.weight(.medium))
                .foregroundStyle(LifeListWidgetTheme.secondaryInk)

            Text("今天也靠近一件事")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(LifeListWidgetTheme.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.78)
        }
        .padding(16)
    }
}

private struct MediumLifeWidget: View {
    let snapshot: LifeListWidgetSnapshot

    var body: some View {
        HStack(alignment: .center, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text("生命进度")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(LifeListWidgetTheme.sky)

                ProgressNumber(snapshot: snapshot, size: 46)

                Text("预计剩余 \(snapshot.remainingDays.formatted()) 天")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(LifeListWidgetTheme.secondaryInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .frame(width: 122, alignment: .leading)

            VStack(alignment: .leading, spacing: 10) {
                Text(snapshot.reminder)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(LifeListWidgetTheme.ink)
                    .lineLimit(3)
                    .minimumScaleFactor(0.82)

                if snapshot.hasFocusDream {
                    FocusDreamPill(snapshot: snapshot)
                } else {
                    Text("写下一件还想完成的事。")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(LifeListWidgetTheme.secondaryInk)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(18)
    }
}

private struct LargeLifeWidget: View {
    let snapshot: LifeListWidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 7) {
                    Text("今天")
                        .font(.caption.weight(.bold))
                        .tracking(2)
                        .foregroundStyle(LifeListWidgetTheme.sky)

                    Text(snapshot.reminder)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(LifeListWidgetTheme.ink)
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)
                }

                Spacer(minLength: 12)

                ProgressNumber(snapshot: snapshot, size: 42)
                    .multilineTextAlignment(.trailing)
            }

            MetricGrid(snapshot: snapshot)

            if snapshot.hasFocusDream {
                FocusDreamPanel(snapshot: snapshot)
            } else {
                Text("给未来留一个名字，然后从今天开始慢慢靠近。")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(LifeListWidgetTheme.secondaryInk)
                    .lineLimit(2)
            }

            Spacer(minLength: 0)
        }
        .padding(20)
    }
}

private struct EmptyWidgetContent: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: "leaf")
                .font(.title2.weight(.semibold))
                .foregroundStyle(LifeListWidgetTheme.mint)

            Text("余生清单")
                .font(.headline.weight(.semibold))
                .foregroundStyle(LifeListWidgetTheme.ink)

            Text("打开 App，先放下一条柔软的人生刻度。")
                .font(.footnote.weight(.medium))
                .foregroundStyle(LifeListWidgetTheme.secondaryInk)
                .lineLimit(4)

            Spacer(minLength: 0)
        }
        .padding(16)
    }
}

private struct ProgressNumber: View {
    let snapshot: LifeListWidgetSnapshot
    let size: CGFloat

    var body: some View {
        Text(snapshot.progressPercentText)
            .font(.system(size: size, weight: .bold, design: .rounded))
            .foregroundStyle(
                LinearGradient(
                    colors: [LifeListWidgetTheme.mint, LifeListWidgetTheme.sky],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .contentTransition(.numericText())
            .lineLimit(1)
            .minimumScaleFactor(0.65)
    }
}

private struct FocusDreamPill: View {
    let snapshot: LifeListWidgetSnapshot

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: "sparkle")
                .font(.caption.weight(.bold))

            Text(snapshot.focusDreamTitle ?? "靠近一个梦想")
                .font(.caption.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.78)
        }
        .foregroundStyle(LifeListWidgetTheme.ink.opacity(0.82))
        .padding(.horizontal, 11)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.56), in: Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.72), lineWidth: 1))
    }
}

private struct FocusDreamPanel: View {
    let snapshot: LifeListWidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("今日靠近")
                .font(.caption.weight(.bold))
                .foregroundStyle(LifeListWidgetTheme.sky)

            Text(snapshot.focusDreamTitle ?? "靠近一个梦想")
                .font(.headline.weight(.semibold))
                .foregroundStyle(LifeListWidgetTheme.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.82)

            if let targetDateText {
                Text(targetDateText)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(LifeListWidgetTheme.secondaryInk)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.5), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.68), lineWidth: 1)
        )
    }

    private var targetDateText: String? {
        guard let targetDate = snapshot.focusDreamTargetDate else { return nil }

        let today = Calendar.current.startOfDay(for: .now)
        let target = Calendar.current.startOfDay(for: targetDate)
        let days = Calendar.current.dateComponents([.day], from: today, to: target).day ?? 0

        if days > 0 {
            return "还有 \(days) 天"
        } else if days == 0 {
            return "就是今天"
        } else {
            return "已经走到这里"
        }
    }
}

private struct MetricGrid: View {
    let snapshot: LifeListWidgetSnapshot

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 9) {
            MetricTile(title: "剩余", value: "\(snapshot.remainingDays.formatted()) 天", icon: "hourglass")
            MetricTile(title: "周末", value: "约 \(snapshot.remainingWeekends.formatted()) 个", icon: "calendar")
            MetricTile(title: "春节", value: "约 \(snapshot.remainingSpringFestivals) 个", icon: "sparkles")
            MetricTile(title: "夏天", value: "约 \(snapshot.remainingSummers) 个", icon: "sun.max")
        }
    }
}

private struct MetricTile: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(LifeListWidgetTheme.mint)
                .frame(width: 18)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(LifeListWidgetTheme.secondaryInk)

                Text(value)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(LifeListWidgetTheme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.42), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
    }
}

private struct LifeListWidgetBackground: View {
    var body: some View {
        LinearGradient(
            stops: [
                .init(color: Color(red: 0.97, green: 0.99, blue: 1.0), location: 0),
                .init(color: Color(red: 0.93, green: 0.99, blue: 0.97), location: 0.55),
                .init(color: Color(red: 0.96, green: 0.95, blue: 1.0), location: 1)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay {
            LinearGradient(
                colors: [
                    LifeListWidgetTheme.sky.opacity(0.14),
                    .clear,
                    LifeListWidgetTheme.mint.opacity(0.12)
                ],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
        }
    }
}

private enum LifeListWidgetTheme {
    static let mint = Color(red: 0.49, green: 0.87, blue: 0.76)
    static let sky = Color(red: 0.56, green: 0.77, blue: 1.0)
    static let ink = Color(red: 0.15, green: 0.20, blue: 0.25)
    static let secondaryInk = Color(red: 0.43, green: 0.48, blue: 0.53)
}

struct LifeListWidgetPreviewProvider: PreviewProvider {
    static var previews: some View {
        Group {
            LifeListWidgetView(entry: LifeListWidgetEntry(date: .now, snapshot: .preview))
                .previewContext(WidgetPreviewContext(family: .systemSmall))

            LifeListWidgetView(entry: LifeListWidgetEntry(date: .now, snapshot: .preview))
                .previewContext(WidgetPreviewContext(family: .systemMedium))

            LifeListWidgetView(entry: LifeListWidgetEntry(date: .now, snapshot: .preview))
                .previewContext(WidgetPreviewContext(family: .systemLarge))
        }
    }
}
