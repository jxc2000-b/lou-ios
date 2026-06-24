import Foundation 

enum ScreenTimeAuthorization {
    case notDetermined 
    case approved
    case denied 
}

final class ScreenTimeController {
    func requestAuthorization() async -> ScreenTimeAuthorization {
        print("[ScreenTime] app has been approved")
        return .approved
    }

    func activate(_ block: AppBlock) async throws {
        print("[ScreenTime] would BLOCK '\(block.name)' → \(block.blockedActivities)")
    }

    func deactivate(_ block: AppBlock) async throws {
        print("[ScreenTime] would UNBLOCK '\(block.name)'")
    }

    func sync(_ blocks: [AppBlock]) async throws {
        for block in blocks where block.isEnabled {
            try await activate(block)
        }
    }
}
