import SwiftUI

/// Add a daily local weather digest. Stub.
struct WeatherDigestConfigView: View {
    @State private var location = ""
    @State private var deliveryTime = Date()

    var body: some View {
        Form {
            Section("Location") {
                TextField("e.g. San Francisco", text: $location)
            }
            Section {
                DatePicker("Time", selection: $deliveryTime, displayedComponents: .hourAndMinute)
            } header: {
                Text("Delivery")
            } footer: {
                Text("A short weather brief delivered to your feed each day.")
            }
        }
        .navigationTitle("Weather Digest")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Add") { /* TODO: persist */ }
                    .disabled(location.isEmpty)
            }
        }
    }
}

#Preview {
    NavigationStack { WeatherDigestConfigView() }
}
