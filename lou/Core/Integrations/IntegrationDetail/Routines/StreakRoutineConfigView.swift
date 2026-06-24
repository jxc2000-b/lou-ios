import SwiftUI

/// Add/configure a streak routine. Stub — inputs are local and not yet persisted.
struct StreakRoutineConfigView: View {
    @State private var name = ""
    @State private var targetPerDay = 1

    var body: some View {
        Form {
            Section("Name") {
                TextField("e.g. Read 20 minutes", text: $name)
            }
            Section {
                Stepper("Times per day: \(targetPerDay)", value: $targetPerDay, in: 1...10)
            } header: {
                Text("Goal")
            } footer: {
                Text("Complete the goal each day to keep your streak alive.")
            }
        }
        .navigationTitle("Streak Routine")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Add") { /* TODO: persist */ }
                    .disabled(name.isEmpty)
            }
        }
    }
}

#Preview {
    NavigationStack { StreakRoutineConfigView() }
}
