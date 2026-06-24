import Foundation
import Observation

/// Shared source of truth for integrations across tabs.
/// Activation here (Profile) determines what appears in Create.
@Observable
final class IntegrationStore {
    /// Integration types the user has activated.
    var activated: Set<IntegrationKind>
    /// Configured instances.
    var instances: [AnyIntegration]
    /// Whether the user has a PRO subscription (stubbed until billing exists).
    var hasPro: Bool

    init(
        activated: Set<IntegrationKind> = Set(IntegrationKind.allCases),
        instances: [AnyIntegration] = AnyIntegration.samples,
        hasPro: Bool = false
    ) {
        self.activated = activated
        self.instances = instances
        self.hasPro = hasPro
    }

    func isActivated(_ kind: IntegrationKind) -> Bool {
        activated.contains(kind)
    }

    func setActivated(_ kind: IntegrationKind, _ isOn: Bool) {
        if isOn { activated.insert(kind) } else { activated.remove(kind) }
    }

    /// Types that should appear in Create (activated only).
    var activatedKinds: [IntegrationKind] {
        IntegrationKind.allCases.filter { activated.contains($0) }
    }

    /// Instances whose type is currently activated.
    var activeInstances: [AnyIntegration] {
        instances.filter { activated.contains($0.kind) }
    }
}
