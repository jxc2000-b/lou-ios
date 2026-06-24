import SwiftUI

struct FeedView: View {
    @State private var items: [FeedItem] = FeedItem.samples
    @State private var expandedID: FeedItemID?
    @State private var savedIDs: Set<FeedItemID> = []

    // Newest first; age determines position in the feed.
    private var sortedItems: [FeedItem] {
        items.sorted { $0.timestamp > $1.timestamp }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                GlassEffectContainer(spacing: 12) {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        ForEach(sortedItems) { item in
                            FeedPostCard(
                                item: item,
                                isExpanded: expandedID == item.id,
                                isSaved: savedIDs.contains(item.id),
                                onToggleExpand: { toggleExpand(item) },
                                onAction: { handle($0, for: item) }
                            )
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
            }
            .scrollIndicators(.hidden)
            .navigationTitle("Feed")
            .background(FeedBackground())
        }
    }

    private func toggleExpand(_ item: FeedItem) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            expandedID = (expandedID == item.id) ? nil : item.id
        }
    }

    private func handle(_ action: FeedAction, for item: FeedItem) {
        switch action {
        case .save:
            if savedIDs.contains(item.id) { savedIDs.remove(item.id) } else { savedIDs.insert(item.id) }
        case .done:
            // TODO: confirm completion of an interactive routine.
            break
        }
    }
}

// MARK: - Actions

private enum FeedAction {
    case done
    case save
}

// MARK: - Post card

private struct FeedPostCard: View {
    let item: FeedItem
    let isExpanded: Bool
    let isSaved: Bool
    let onToggleExpand: () -> Void
    let onAction: (FeedAction) -> Void

    private var kind: IntegrationKind { item.kind ?? .cyclicRoutine }
    private var hasActions: Bool { kind == .interactiveRoutine || item.link != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header
            content
            if hasActions {
                ActionBar(item: item, onAction: onAction)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassEffect(in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .onTapGesture(perform: onToggleExpand)
    }

    private var header: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle().fill(kind.tint.gradient)
                Image(systemName: kind.systemImage)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 34, height: 34)

            Text(item.displayName)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)

            Spacer(minLength: 8)

            if item.seenAt == nil {
                Circle().fill(kind.tint).frame(width: 7, height: 7)
            }

            Button {
                onAction(.save)
            } label: {
                Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(isSaved ? AnyShapeStyle(kind.tint) : AnyShapeStyle(.secondary))
            }
            .buttonStyle(.plain)

            Text(item.shortTimestamp)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch kind {
        case .weatherDigest:
            WeatherContent(item: item)
        case .streakRoutine:
            StreakContent(item: item)
        case .youtubeDigest:
            VideoDigestContent(item: item, kind: kind, isExpanded: isExpanded)
        default:
            TextContent(item: item, isExpanded: isExpanded)
        }
    }
}

// MARK: - Content variants

private struct TextContent: View {
    let item: FeedItem
    let isExpanded: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let title = item.alert?.title {
                Text(title).font(.subheadline.weight(.semibold))
            }
            Text(item.message)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .lineLimit(isExpanded ? nil : 3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Only YouTube digests carry a thumbnail preview.
private struct VideoDigestContent: View {
    let item: FeedItem
    let kind: IntegrationKind
    let isExpanded: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(kind.tint.gradient)
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .frame(height: 110)
            .frame(maxWidth: .infinity)

            Text(item.message)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .lineLimit(isExpanded ? nil : 3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct WeatherContent: View {
    let item: FeedItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "cloud.sun.fill")
                .font(.system(size: 30))
                .symbolRenderingMode(.multicolor)
            Text(item.message)
                .font(.subheadline)
                .foregroundStyle(.primary)
            Spacer(minLength: 0)
        }
    }
}

private struct StreakContent: View {
    let item: FeedItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "flame.fill")
                .font(.system(size: 28))
                .foregroundStyle(.orange.gradient)
            VStack(alignment: .leading, spacing: 2) {
                if let title = item.alert?.title {
                    Text(title).font(.subheadline.weight(.bold))
                }
                Text(item.message)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
    }
}

// MARK: - Action bar

private struct ActionBar: View {
    let item: FeedItem
    let onAction: (FeedAction) -> Void

    private var kind: IntegrationKind { item.kind ?? .cyclicRoutine }

    var body: some View {
        HStack {
            if kind == .interactiveRoutine {
                Button {
                    onAction(.done)
                } label: {
                    Label(item.alert?.actionLabel ?? "Mark done", systemImage: "checkmark")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
                .tint(kind.tint)
                .controlSize(.small)
            } else if let link = item.link {
                Link(destination: link) {
                    Label(item.alert?.actionLabel ?? "Open", systemImage: "arrow.up.right")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .tint(kind.tint)
                .controlSize(.small)
            }
            Spacer()
        }
    }
}

// MARK: - Background

private struct FeedBackground: View {
    var body: some View {
        EmptyView()
    }
}

// MARK: - Display helpers

private extension FeedItem {
    /// Source name shown in the header. Digests get a "Daily Digest" suffix.
    var displayName: String {
        switch kind {
        case .articleDigest, .youtubeDigest:
            return "\(sourceName) Daily Digest"
        default:
            return sourceName
        }
    }

    /// Compact, non-ticking age label: "now", "2m", "1h", "3d".
    var shortTimestamp: String {
        let seconds = max(0, Date().timeIntervalSince(timestamp))
        switch seconds {
        case ..<60: return "now"
        case ..<3600: return "\(Int(seconds / 60))m"
        case ..<86_400: return "\(Int(seconds / 3600))h"
        default: return "\(Int(seconds / 86_400))d"
        }
    }
}

// MARK: - Sample data

private extension FeedItem {
    static let samples: [FeedItem] = [
        // Cyclic Routine
        FeedItem(
            id: UUID(),
            integrationID: nil,
            kind: .cyclicRoutine,
            sourceName: "Vitamin D",
            message: "Time to take your Vitamin D. Stay on top of your daily routine.",
            timestamp: Date().addingTimeInterval(-90),
            alert: FeedAlert(level: .important, title: "Daily reminder", actionLabel: nil, link: nil),
            link: nil,
            seenAt: nil,
            createdAt: Date()
        ),
        // Interactive Routine
        FeedItem(
            id: UUID(),
            integrationID: nil,
            kind: .interactiveRoutine,
            sourceName: "Replace Your contacts",
            message: "Did you replace your weekly contact lenses yet? Tap to confirm.",
            timestamp: Date().addingTimeInterval(-600),
            alert: FeedAlert(level: .important, title: "Confirm routine", actionLabel: "Mark done", link: nil),
            link: nil,
            seenAt: nil,
            createdAt: Date()
        ),
        // Streak Routine
        FeedItem(
            id: UUID(),
            integrationID: nil,
            kind: .streakRoutine,
            sourceName: "Read 20 Minutes",
            message: "You're on a 4-day reading streak — keep it going today!",
            timestamp: Date().addingTimeInterval(-1800),
            alert: FeedAlert(level: .informational, title: "4-day streak", actionLabel: nil, link: nil),
            link: nil,
            seenAt: nil,
            createdAt: Date()
        ),
        // Article Digest
        FeedItem(
            id: UUID(),
            integrationID: nil,
            kind: .articleDigest,
            sourceName: "Atomic Habits — Ch. 3",
            message: "James Clear: Make it obvious. Design your environment so good habits are the path of least resistance.",
            timestamp: Date().addingTimeInterval(-3600),
            alert: FeedAlert(level: .informational, title: nil, actionLabel: "Read more", link: "https://example.com/article"),
            link: URL(string: "https://example.com/article"),
            seenAt: Date(),
            createdAt: Date()
        ),
        // YouTube Digest
        FeedItem(
            id: UUID(),
            integrationID: nil,
            kind: .youtubeDigest,
            sourceName: "SwiftUI in 100 Seconds",
            message: "FireShip: SwiftUI is declarative — you describe what the UI should look like for any given state.",
            timestamp: Date().addingTimeInterval(-5400),
            alert: FeedAlert(level: .informational, title: nil, actionLabel: "Watch", link: "https://youtube.com/watch?v=abc"),
            link: URL(string: "https://youtube.com/watch?v=abc"),
            seenAt: Date(),
            createdAt: Date()
        ),
        // Weather Digest
        FeedItem(
            id: UUID(),
            integrationID: nil,
            kind: .weatherDigest,
            sourceName: "Morning Weather",
            message: "Clear skies in San Francisco today, high of 68°. A good day for a walk.",
            timestamp: Date().addingTimeInterval(-7200),
            alert: FeedAlert(level: .informational, title: nil, actionLabel: nil, link: nil),
            link: nil,
            seenAt: Date(),
            createdAt: Date()
        ),
        // RSS Subscription
        FeedItem(
            id: UUID(),
            integrationID: nil,
            kind: .rssSubscription,
            sourceName: "The Verge",
            message: "Apple announces new accessibility features coming to iOS later this year.",
            timestamp: Date().addingTimeInterval(-9000),
            alert: FeedAlert(level: .informational, title: "New in your feed", actionLabel: "Open", link: "https://www.theverge.com"),
            link: URL(string: "https://www.theverge.com"),
            seenAt: Date(),
            createdAt: Date()
        )
    ]
}

#Preview {
    FeedView()
}
