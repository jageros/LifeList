import SwiftUI

struct AppScreen<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ZStack {
            FreshGradientBackground()
            content
        }
    }
}

struct FreshGradientBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                AppTheme.skyMist,
                AppTheme.mintMist,
                AppTheme.lavenderMist
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(alignment: .topTrailing) {
            Circle()
                .fill(AppTheme.sky.opacity(0.28))
                .frame(width: 260, height: 260)
                .blur(radius: 68)
                .offset(x: 82, y: -72)
        }
        .overlay(alignment: .leading) {
            Circle()
                .fill(AppTheme.mint.opacity(0.22))
                .frame(width: 220, height: 220)
                .blur(radius: 66)
                .offset(x: -92, y: 42)
        }
        .overlay(alignment: .bottomTrailing) {
            Circle()
                .fill(AppTheme.lavender.opacity(0.24))
                .frame(width: 250, height: 250)
                .blur(radius: 74)
                .offset(x: 80, y: 70)
        }
        .ignoresSafeArea()
    }
}

struct SectionTitle: View {
    let title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.headline)
                .foregroundStyle(AppTheme.ink)

            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct GlassPanel<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content.lifeCardStyle()
    }
}

struct GradientPillButton: View {
    let title: String
    var systemImage: String?
    var isDisabled = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                }

                Text(title)
                    .font(.headline)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(AppTheme.primaryGradient, in: Capsule())
            .shadow(color: AppTheme.sky.opacity(0.24), radius: 18, x: 0, y: 10)
            .opacity(isDisabled ? 0.45 : 1)
        }
        .disabled(isDisabled)
        .buttonStyle(.plain)
    }
}

struct StoryRevealView: View {
    let lines: [String]
    @Binding var visibleCount: Int
    var alignment: HorizontalAlignment = .leading

    var isComplete: Bool {
        visibleCount >= lines.count
    }

    var body: some View {
        VStack(alignment: alignment, spacing: 12) {
            ForEach(Array(lines.prefix(max(visibleCount, 0)).enumerated()), id: \.offset) { index, line in
                Text(line)
                    .font(index == 0 ? .largeTitle.bold() : .title3.weight(.medium))
                    .foregroundStyle(index == 0 ? AppTheme.ink : AppTheme.secondaryInk)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.86), value: visibleCount)
        .frame(maxWidth: .infinity, alignment: alignment == .center ? .center : .leading)
        .contentShape(Rectangle())
        .onTapGesture {
            revealNext()
        }
    }

    func revealNext() {
        guard !isComplete else { return }
        visibleCount += 1
    }
}

struct MetricCapsule: View {
    let title: String
    let value: String
    let systemImage: String
    var tint: Color = AppTheme.mint

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(tint.opacity(0.18))
                    .frame(width: 38, height: 38)

                Image(systemName: systemImage)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(tint)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)

                Text(title)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryInk)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: Capsule())
        .background(Color.white.opacity(0.62), in: Capsule())
        .overlay(Capsule().stroke(.white.opacity(0.82), lineWidth: 1))
        .shadow(color: AppTheme.shadow, radius: 18, x: 0, y: 10)
    }
}

struct DreamBubbleInput: View {
    @Binding var text: String
    let placeholder: String
    var actionTitle = "加入"
    let action: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.never)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.76), in: Capsule())
                .overlay(Capsule().stroke(AppTheme.sky.opacity(0.22), lineWidth: 1))

            Button(action: action) {
                Text(actionTitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(AppTheme.primaryGradient, in: Capsule())
            }
            .disabled(text.trimmed.isEmpty)
            .opacity(text.trimmed.isEmpty ? 0.45 : 1)
        }
    }
}

struct FloatingAddButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: "plus")
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal, 22)
                .padding(.vertical, 15)
                .background(AppTheme.primaryGradient, in: Capsule())
                .shadow(color: AppTheme.sky.opacity(0.26), radius: 24, x: 0, y: 12)
        }
        .buttonStyle(.plain)
    }
}

struct StatTile: View {
    let title: String
    let value: String
    let systemImage: String
    var tint: Color = AppTheme.mint

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: systemImage)
                .font(.headline)
                .foregroundStyle(tint)

            Text(value)
                .font(.title3.bold())
                .foregroundStyle(AppTheme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(title)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .lifeCardStyle()
    }
}

struct LifeProgressRing: View {
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Text(progress.formatted(.percent.precision(.fractionLength(1))))
                    .font(.system(size: 56, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppTheme.ink)
                    .minimumScaleFactor(0.72)

                Spacer()

                Text("人生进度")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryInk)
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.72))
                        .overlay(Capsule().stroke(.white.opacity(0.9), lineWidth: 1))

                    Capsule()
                        .fill(AppTheme.primaryGradient)
                        .frame(width: max(proxy.size.width * progress, 16))
                        .shadow(color: AppTheme.mint.opacity(0.28), radius: 12, x: 0, y: 6)
                }
            }
            .frame(height: 18)

            Text("不是倒计时，是一条还在流动的生命轨道。")
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryInk)
        }
        .lifeCardStyle()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("人生进度 \(progress.formatted(.percent.precision(.fractionLength(1))))")
    }
}

struct EmptyStateView: View {
    let title: String
    let message: String
    var systemImage: String = "sparkles"

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.title2)
                .foregroundStyle(AppTheme.sky)

            Text(title)
                .font(.headline)
                .foregroundStyle(AppTheme.ink)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryInk)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .lifeCardStyle()
    }
}

struct DreamCategoryBadge: View {
    let category: DreamCategory

    var body: some View {
        Label(category.shortTitle, systemImage: category.systemImage)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .foregroundStyle(category.tint)
            .background(category.tint.opacity(0.14), in: Capsule())
            .overlay(Capsule().stroke(category.tint.opacity(0.16), lineWidth: 1))
    }
}

struct StatusBadge: View {
    let status: DreamStatus

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 7, height: 7)

            Text(status.title)
                .font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .foregroundStyle(AppTheme.ink.opacity(0.78))
        .background(color.opacity(0.15), in: Capsule())
    }

    private var color: Color {
        switch status {
        case .planned: AppTheme.sky
        case .inProgress: AppTheme.mint
        case .completed: AppTheme.lavender
        case .paused: AppTheme.secondaryInk
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 320
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)

            if x > 0, x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }

            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }

        return CGSize(width: width, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)

            if x > bounds.minX, x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }

            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
