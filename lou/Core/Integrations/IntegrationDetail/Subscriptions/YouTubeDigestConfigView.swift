import SwiftUI

/// Add a YouTube video to digest from its transcript. Stub.
struct YouTubeDigestConfigView: View {
    @State private var videoURL = ""
    @State private var byteCount = 5

    var body: some View {
        Form {
            Section("Video link") {
                TextField("https://youtube.com/watch?v=…", text: $videoURL)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
            }
            Section {
                Stepper("Bytes: \(byteCount)", value: $byteCount, in: 3...10)
            } header: {
                Text("Delivery")
            } footer: {
                Text("We grab the transcript and digest it into short bytes.")
            }
        }
        .navigationTitle("YouTube Digest")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Add") { /* TODO: persist */ }
                    .disabled(videoURL.isEmpty)
            }
        }
    }
}

#Preview {
    NavigationStack { YouTubeDigestConfigView() }
}
