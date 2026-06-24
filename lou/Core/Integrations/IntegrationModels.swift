import Foundation

// MARK: - Taxonomy

/// The two families every integration belongs to.
enum IntegrationFamily: String, Codable, CaseIterable, Identifiable {
    case routine
    case subscription

    var id: String { rawValue }

    var title: String {
        switch self {
        case .routine: return "Routines"
        case .subscription: return "Subscriptions"
        }
    }

    /// Title used for the user's own configured items (Create tab).
    var ownedTitle: String {
        switch self {
        case .routine: return "My Routines"
        case .subscription: return "My Subscriptions"
        }
    }
}

/// The 7 concrete integration types.
enum IntegrationKind: String, Codable, CaseIterable, Identifiable {
    case cyclicRoutine
    case streakRoutine
    case interactiveRoutine
    case articleDigest
    case youtubeDigest
    case weatherDigest
    case rssSubscription

    var id: String { rawValue }

    var family: IntegrationFamily {
        switch self {
        case .cyclicRoutine, .streakRoutine, .interactiveRoutine:
            return .routine
        case .articleDigest, .youtubeDigest, .weatherDigest, .rssSubscription:
            return .subscription
        }
    }

    var title: String {
        switch self {
        case .cyclicRoutine: return "Cyclic Routine"
        case .streakRoutine: return "Streak Routine"
        case .interactiveRoutine: return "Interactive Routine"
        case .articleDigest: return "Article Digest"
        case .youtubeDigest: return "YouTube Digest"
        case .weatherDigest: return "Weather Digest"
        case .rssSubscription: return "RSS Subscription"
        }
    }

    var subtitle: String {
        switch self {
        case .cyclicRoutine: return "Repeating nudge on a schedule"
        case .streakRoutine: return "Build a daily habit streak"
        case .interactiveRoutine: return "Confirm you did it"
        case .articleDigest: return "Read a PDF or link in short bytes"
        case .youtubeDigest: return "Digest a video's transcript"
        case .weatherDigest: return "Daily local weather"
        case .rssSubscription: return "Curated feed updates"
        }
    }

    var systemImage: String {
        switch self {
        case .cyclicRoutine: return "arrow.triangle.2.circlepath"
        case .streakRoutine: return "flame.fill"
        case .interactiveRoutine: return "checkmark.circle.fill"
        case .articleDigest: return "doc.text.fill"
        case .youtubeDigest: return "play.rectangle.fill"
        case .weatherDigest: return "cloud.sun.fill"
        case .rssSubscription: return "dot.radiowaves.up.forward"
        }
    }

    /// Whether this integration requires a PRO subscription to activate.
    var isPro: Bool {
        switch self {
        case _:
            return false
        }
    }
}

// MARK: - Grandfather protocol

/// Shared shape for every integration, routine or subscription.
protocol Integration: Identifiable, Codable {
    var id: IntegrationID { get }
    var name: String { get }
    var isEnabled: Bool { get }
    var createdAt: Date { get }
    var kind: IntegrationKind { get }
}

/// Marker refinements so call sites can constrain to a family.
protocol Routine: Integration {}
protocol Subscription: Integration {}

// MARK: - Routines

struct CyclicRoutine: Routine {
    let id: IntegrationID
    var name: String
    var isEnabled: Bool
    var createdAt: Date

    var times: [TimeOfDay]
    var days: [Weekday]

    var kind: IntegrationKind { .cyclicRoutine }
}

struct StreakRoutine: Routine {
    let id: IntegrationID
    var name: String
    var isEnabled: Bool
    var createdAt: Date

    var currentStreak: Int
    var targetPerDay: Int

    var kind: IntegrationKind { .streakRoutine }
}

struct InteractiveRoutine: Routine {
    let id: IntegrationID
    var name: String
    var isEnabled: Bool
    var createdAt: Date

    var prompt: String
    var times: [TimeOfDay]

    var kind: IntegrationKind { .interactiveRoutine }
}

// MARK: - Subscriptions

struct ArticleDigest: Subscription {
    let id: IntegrationID
    var name: String
    var isEnabled: Bool
    var createdAt: Date

    var sourceURL: URL?
    var byteCount: Int

    var kind: IntegrationKind { .articleDigest }
}

struct YouTubeDigest: Subscription {
    let id: IntegrationID
    var name: String
    var isEnabled: Bool
    var createdAt: Date

    var videoURL: URL?
    var byteCount: Int

    var kind: IntegrationKind { .youtubeDigest }
}

struct WeatherDigest: Subscription {
    let id: IntegrationID
    var name: String
    var isEnabled: Bool
    var createdAt: Date

    var locationName: String
    var deliveryTime: TimeOfDay

    var kind: IntegrationKind { .weatherDigest }
}

struct RSSSubscription: Subscription {
    let id: IntegrationID
    var name: String
    var isEnabled: Bool
    var createdAt: Date

    var feedTitle: String
    var feedURL: URL?

    var kind: IntegrationKind { .rssSubscription }
}

// MARK: - Heterogeneous wrapper

/// Type-erased wrapper so a single list can hold any integration type.
enum AnyIntegration: Identifiable {
    case cyclicRoutine(CyclicRoutine)
    case streakRoutine(StreakRoutine)
    case interactiveRoutine(InteractiveRoutine)
    case articleDigest(ArticleDigest)
    case youtubeDigest(YouTubeDigest)
    case weatherDigest(WeatherDigest)
    case rssSubscription(RSSSubscription)

    var base: any Integration {
        switch self {
        case .cyclicRoutine(let v): return v
        case .streakRoutine(let v): return v
        case .interactiveRoutine(let v): return v
        case .articleDigest(let v): return v
        case .youtubeDigest(let v): return v
        case .weatherDigest(let v): return v
        case .rssSubscription(let v): return v
        }
    }

    var id: IntegrationID { base.id }
    var name: String { base.name }
    var isEnabled: Bool { base.isEnabled }
    var kind: IntegrationKind { base.kind }
    var family: IntegrationFamily { base.kind.family }
}

// MARK: - Sample data

extension AnyIntegration {
    static let samples: [AnyIntegration] = [
        .cyclicRoutine(CyclicRoutine(
            id: UUID(), name: "Vitamin D", isEnabled: true, createdAt: Date(),
            times: [TimeOfDay(hour: 9, minute: 0)], days: Array(Weekday.allCases)
        )),
        .interactiveRoutine(InteractiveRoutine(
            id: UUID(), name: "Take contacts out", isEnabled: true, createdAt: Date(),
            prompt: "Did you remove your contact lenses?",
            times: [TimeOfDay(hour: 22, minute: 30)]
        )),
        .streakRoutine(StreakRoutine(
            id: UUID(), name: "Read 20 minutes", isEnabled: true, createdAt: Date(),
            currentStreak: 4, targetPerDay: 1
        )),
        .articleDigest(ArticleDigest(
            id: UUID(), name: "Atomic Habits — Ch. 3", isEnabled: true, createdAt: Date(),
            sourceURL: URL(string: "https://example.com/article"), byteCount: 5
        )),
        .youtubeDigest(YouTubeDigest(
            id: UUID(), name: "SwiftUI in 100s", isEnabled: false, createdAt: Date(),
            videoURL: URL(string: "https://youtube.com/watch?v=abc"), byteCount: 5
        )),
        .weatherDigest(WeatherDigest(
            id: UUID(), name: "Morning Weather", isEnabled: true, createdAt: Date(),
            locationName: "San Francisco", deliveryTime: TimeOfDay(hour: 7, minute: 30)
        )),
        .rssSubscription(RSSSubscription(
            id: UUID(), name: "The Verge", isEnabled: true, createdAt: Date(),
            feedTitle: "The Verge", feedURL: URL(string: "https://www.theverge.com/rss/index.xml")
        ))
    ]
}
