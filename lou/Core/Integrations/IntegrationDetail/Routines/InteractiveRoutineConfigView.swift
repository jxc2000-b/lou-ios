import SwiftUI

/// Add/configure an interactive routine that asks the user to confirm. Stub.
struct InteractiveRoutineConfigView: View {
    @State private var name = ""
    @State private var prompt = ""
    @State private var time = Date()

    var body: some View {
        Form {
            Section("Name") {
                TextField("e.g. Take contacts out", text: $name)
            }
            Section("Confirmation prompt") {
                TextField("e.g. Did you remove your contact lenses?", text: $prompt, axis: .vertical)
                    .lineLimit(2...4)
            }
            Section("Schedule") {
                DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
            }
        }
        .navigationTitle("Interactive Routine")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Add") { /* TODO: persist */ }
                    .disabled(name.isEmpty)
            }
        }
    }
}

#Preview {
    NavigationStack { InteractiveRoutineConfigView() }
}
