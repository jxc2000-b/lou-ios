import SwiftUI

/// The Create tab: browse and add integrations.
/// Only types activated in Profile appear here.
struct CreateNotifsView: View {
    @Environment(IntegrationStore.self) private var store

    var body: some View {
        NavigationStack {
            List {
                ForEach(IntegrationFamily.allCases) { family in
                    let items = store.activeInstances.filter { $0.family == family }
                    if !items.isEmpty {
                        Section(family.ownedTitle) {
                            ForEach(items) { integration in
                                NavigationLink {
                                    IntegrationDetailView(integration: integration)
                                } label: {
                                    IntegrationRow(
                                        kind: integration.kind,
                                        title: integration.name,
                                        isEnabled: integration.isEnabled
                                    )
                                }
                            }
                        }
                    }
                }

                Section {
                    NavigationLink {
                        IntegrationCatalogView()
                    } label: {
                        Label("Add Subscription or Routine", systemImage: "plus.circle.fill")
                    }
                } footer: {
                    if store.activatedKinds.isEmpty {
                        Text("Error: Something went wrong, Integrations not loaded")
                    }
                }
            }
            .navigationTitle("Create")
        }
    }
}

#Preview {
    CreateNotifsView()
        .environment(IntegrationStore())
}
