import SwiftUI

/// Subscribe to a curated RSS feed. Stub — feeds come from a curated list.
struct RSSSubscriptionConfigView: View {
    // Curated feeds the user can pick from (placeholder list).
    private let curatedFeeds = ["The Verge", "Hacker News", "NASA", "Ars Technica"]
    @State private var selected: String?

    var body: some View {
        Form {
            Section {
                ForEach(curatedFeeds, id: \.self) { feed in
                    Button {
                        selected = feed
                    } label: {
                        HStack {
                            Text(feed)
                                .foregroundStyle(.primary)
                            Spacer()
                            if selected == feed {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.tint)
                            }
                        }
                    }
                }
            } header: {
                Text("Curated feeds")
            } footer: {
                Text("Stay informed on a topic while taking a break from social media.")
            }
        }
        .navigationTitle("RSS Subscription")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Add") { /* TODO: persist */ }
                    .disabled(selected == nil)
            }
        }
    }
}

#Preview {
    NavigationStack { RSSSubscriptionConfigView() }
}
