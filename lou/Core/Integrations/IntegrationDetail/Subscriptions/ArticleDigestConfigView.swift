import SwiftUI

/// Import an article (link or PDF) to digest into short bytes. Stub.
struct ArticleDigestConfigView: View {
    @State private var link = ""
    @State private var byteCount = 5

    var body: some View {
        Form {
            Section("Article link") {
                TextField("https://…", text: $link)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
            }
            Section {
                Button {
                    // TODO: present document picker for PDF import
                } label: {
                    Label("Import PDF", systemImage: "doc.badge.plus")
                }
            }
            Section {
                Stepper("Bytes: \(byteCount)", value: $byteCount, in: 3...10)
            } header: {
                Text("Delivery")
            } footer: {
                Text("The article is split into short bytes, nudged to you over time.")
            }
        }
        .navigationTitle("Article Digest")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Add") { /* TODO: persist */ }
                    .disabled(link.isEmpty)
            }
        }
    }
}

#Preview {
    NavigationStack { ArticleDigestConfigView() }
}
