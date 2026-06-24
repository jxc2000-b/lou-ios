import Foundation

struct FeedItem: Codable, Identifiable {
    let id: FeedItemID
    var integrationID: IntegrationID?
    var kind: IntegrationKind?
    var sourceName: String
    var message: String
    var timestamp: Date
    var alert: FeedAlert?
    var link: URL?
    var seenAt: Date?
    var createdAt: Date
}

struct FeedAlert: Codable {
    var level: AlertLevel
    var title: String?
    var actionLabel: String?
    var link: String?
}

enum AlertLevel: String, Codable {
    case informational
    case important
    case critical
}

