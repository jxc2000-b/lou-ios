import Foundation

struct AppBlock: Codable, Identifiable {
    let id: BlockID
    var name: String
    var schedule: BlockSchedule
    var blockedActivities: [String] = []
    var breakPolicy: BreakPolicy
    var passthrough: Placeholder
    var settings: Placeholder
    var isEnabled: Bool
    var createdAt: Date
    var updatedAt: Date
}

extension AppBlock {
    /// A blank block for the create flow.
    static func draft() -> AppBlock {
        let now = Date()
        return AppBlock(
            id: UUID(),
            name: "",
            schedule: .default,
            blockedActivities: [],
            breakPolicy: .none,
            passthrough: Placeholder(),
            settings: Placeholder(),
            isEnabled: true,
            createdAt: now,
            updatedAt: now
        )
    }
}

// MARK: - Schedule

struct BlockSchedule: Codable, Hashable {
    var from: TimeOfDay
    var to: TimeOfDay
    var days: [Weekday]

    static let `default` = BlockSchedule(
        from: TimeOfDay(hour: 22, minute: 0),
        to: TimeOfDay(hour: 7, minute: 0),
        days: Weekday.allCases
    )
}

// MARK: - Break policy

enum BreakPolicy: String, Codable, CaseIterable, Identifiable {
    case none
    case easy
    case hard

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: return "No Breaks"
        case .easy: return "Easy Breaks"
        case .hard: return "Hard Breaks"
        }
    }

    var detail: String {
        switch self {
        case .none: return "Apps stay blocked for the whole schedule."
        case .easy: return "Take a quick break with a single tap."
        case .hard: return "Breaks require extra friction before access."
        }
    }
}

// MARK: - Time / day primitives

struct TimeOfDay: Codable, Hashable {
    var hour: Int
    var minute: Int
}

extension TimeOfDay {
    /// Bridge to/from `Date` for use with `DatePicker`.
    init(date: Date, calendar: Calendar = .current) {
        let c = calendar.dateComponents([.hour, .minute], from: date)
        self.init(hour: c.hour ?? 0, minute: c.minute ?? 0)
    }

    func date(calendar: Calendar = .current) -> Date {
        calendar.date(from: DateComponents(hour: hour, minute: minute)) ?? Date()
    }
}

enum Weekday: Int, Codable, CaseIterable, Identifiable {
    case sunday = 1
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday

    var id: Int { rawValue }

    /// Short label for compact day selectors.
    var shortLabel: String {
        switch self {
        case .sunday: return "Sun"
        case .monday: return "Mon"
        case .tuesday: return "Tue"
        case .wednesday: return "Wed"
        case .thursday: return "Thu"
        case .friday: return "Fri"
        case .saturday: return "Sat"
        }
    }
}
