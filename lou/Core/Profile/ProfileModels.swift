import Foundation
import FamilyControls

struct UserProfile: Codable, Identifiable {
    let id: UserID
    var displayName: String?
    var email: String
    var createdAt: Date
}