import SwiftUI

/// The 7 available integration types, each with a switch to activate it.
/// PRO types require a subscription before they can be turned on.
struct IntegrationsView: View {
    var body: some View {
        List {
            ForEach(IntegrationFamily.allCases) { family in
                Section(family.title) {
                    ForEach(IntegrationKind.allCases.filter { $0.family == family }) { kind in
                        IntegrationTypeRow(kind: kind)
                    }
                }
            }
        }
        .navigationTitle("Integrations")
    }
}

// MARK: - Type row

private struct IntegrationTypeRow: View {
    let kind: IntegrationKind

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: kind.systemImage)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(kind.tint, in: RoundedRectangle(cornerRadius: 6, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(kind.title)
                Text(kind.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if kind.isPro {
                ProBadge()
            }
        }
    }
}

private struct ProBadge: View {
    var body: some View {
        Text("PRO")
            .font(.caption2.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(.orange, in: Capsule())
    }
}

// MARK: - Catalog (browse the 7 types to add)

struct IntegrationCatalogView: View {
    @Environment(IntegrationStore.self) private var store

    var body: some View {
        List {
            ForEach(IntegrationFamily.allCases) { family in
                let kinds = store.activatedKinds.filter { $0.family == family }
                if !kinds.isEmpty {
                    Section(family.title) {
                        ForEach(kinds) { kind in
                            NavigationLink {
                                kind.configView
                            } label: {
                                IntegrationRow(
                                    kind: kind,
                                    title: kind.title,
                                    subtitle: kind.subtitle
                                )
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Add Integration")
    }
}

// MARK: - Shared row

struct IntegrationRow: View {
    let kind: IntegrationKind
    let title: String
    var subtitle: String? = nil
    var isEnabled: Bool? = nil

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        } icon: {
            Image(systemName: kind.systemImage)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(kind.tint, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
        .badge(isEnabled == false ? "Off" : nil)
    }
}

// MARK: - Presentation helpers

extension IntegrationKind {
    /// Tint color for icons. Lives in the view layer so the model stays UIKit/SwiftUI-free.
    var tint: Color {
        switch self {
        case .cyclicRoutine: return .blue
        case .streakRoutine: return .orange
        case .interactiveRoutine: return .green
        case .articleDigest: return .indigo
        case .youtubeDigest: return .red
        case .weatherDigest: return .cyan
        case .rssSubscription: return .purple
        }
    }

    /// Config screen used when adding this integration type.
    @ViewBuilder
    var configView: some View {
        switch self {
        case .cyclicRoutine: CyclicRoutineConfigView()
        case .streakRoutine: StreakRoutineConfigView()
        case .interactiveRoutine: InteractiveRoutineConfigView()
        case .articleDigest: ArticleDigestConfigView()
        case .youtubeDigest: YouTubeDigestConfigView()
        case .weatherDigest: WeatherDigestConfigView()
        case .rssSubscription: RSSSubscriptionConfigView()
        }
    }
}

#Preview {
    NavigationStack { IntegrationsView() }
        .environment(IntegrationStore())
}
