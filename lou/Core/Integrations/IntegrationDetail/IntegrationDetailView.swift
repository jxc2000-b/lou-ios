import SwiftUI

/// Read-only view of a configured integration. No editing.
struct IntegrationDetailView: View {
    let integration: AnyIntegration

    var body: some View {
        Form {
            Section {
                LabeledContent("Type", value: integration.kind.title)
                LabeledContent("Status", value: integration.isEnabled ? "On" : "Off")
            }

            Section("Details") {
                ForEach(detailRows, id: \.label) { row in
                    LabeledContent(row.label, value: row.value)
                }
            }
        }
        .navigationTitle(integration.name)
    }

    // Type-specific fields, flattened into label/value pairs for display.
    private var detailRows: [(label: String, value: String)] {
        switch integration {
        case .cyclicRoutine(let r):
            return [
                ("Times", r.times.map(\.display).joined(separator: ", ")),
                ("Days", r.days.count == Weekday.allCases.count ? "Every day" : "\(r.days.count) days")
            ]
        case .streakRoutine(let r):
            return [
                ("Current streak", "\(r.currentStreak) days"),
                ("Target per day", "\(r.targetPerDay)")
            ]
        case .interactiveRoutine(let r):
            return [
                ("Prompt", r.prompt),
                ("Times", r.times.map(\.display).joined(separator: ", "))
            ]
        case .articleDigest(let s):
            return [
                ("Source", s.sourceURL?.absoluteString ?? "—"),
                ("Bytes", "\(s.byteCount)")
            ]
        case .youtubeDigest(let s):
            return [
                ("Video", s.videoURL?.absoluteString ?? "—"),
                ("Bytes", "\(s.byteCount)")
            ]
        case .weatherDigest(let s):
            return [
                ("Location", s.locationName),
                ("Delivery time", s.deliveryTime.display)
            ]
        case .rssSubscription(let s):
            return [
                ("Feed", s.feedTitle),
                ("URL", s.feedURL?.absoluteString ?? "—")
            ]
        }
    }
}

extension TimeOfDay {
    var display: String {
        String(format: "%02d:%02d", hour, minute)
    }
}

#Preview {
    NavigationStack {
        IntegrationDetailView(integration: AnyIntegration.samples[0])
    }
}
