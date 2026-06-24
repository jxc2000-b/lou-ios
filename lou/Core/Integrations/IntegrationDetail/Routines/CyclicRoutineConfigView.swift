import SwiftUI

/// Add/configure a cyclic routine. Stub — inputs are local and not yet persisted.
struct CyclicRoutineConfigView: View {
    @State private var name = ""
    @State private var time = Date()
    @State private var days: Set<Weekday> = Set(Weekday.allCases)

    var body: some View {
        Form {
            Section("Name") {
                TextField("e.g. Vitamin D", text: $name)
            }
            Section("Schedule") {
                DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
            }
            Section("Days") {
                ForEach(Weekday.allCases, id: \.self) { day in
                    Toggle(day.label, isOn: Binding(
                        get: { days.contains(day) },
                        set: { isOn in
                            if isOn { days.insert(day) } else { days.remove(day) }
                        }
                    ))
                }
            }
        }
        .navigationTitle("Cyclic Routine")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Add") { /* TODO: persist */ }
                    .disabled(name.isEmpty)
            }
        }
    }
}

extension Weekday {
    var label: String {
        switch self {
        case .sunday: return "Sunday"
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        }
    }
}

#Preview {
    NavigationStack { CyclicRoutineConfigView() }
}
