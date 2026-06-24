import SwiftUI

/// Whether the config view is creating a new block or editing an existing one.
enum BlockConfigMode {
    case create
    case edit(AppBlock)

    var isEditing: Bool {
        if case .edit = self { return true }
        return false
    }
}

/// Reusable create/edit form for a block. Backed by a local draft until saved.
struct BlockConfigView: View {
    let mode: BlockConfigMode
    let onSave: (AppBlock) -> Void
    var onDelete: (() -> Void)? = nil

    @Environment(\.dismiss) private var dismiss

    // Editable draft fields.
    @State private var name: String
    @State private var from: Date
    @State private var to: Date
    @State private var days: Set<Weekday>
    @State private var apps: Set<String>
    @State private var breakPolicy: BreakPolicy
    @State private var isEnabled: Bool

    private let original: AppBlock

    init(mode: BlockConfigMode, onSave: @escaping (AppBlock) -> Void, onDelete: (() -> Void)? = nil) {
        self.mode = mode
        self.onSave = onSave
        self.onDelete = onDelete

        let block: AppBlock
        switch mode {
        case .create: block = .draft()
        case .edit(let existing): block = existing
        }
        self.original = block
        _name = State(initialValue: block.name)
        _from = State(initialValue: block.schedule.from.date())
        _to = State(initialValue: block.schedule.to.date())
        _days = State(initialValue: Set(block.schedule.days))
        _apps = State(initialValue: Set(block.blockedActivities))
        _breakPolicy = State(initialValue: block.breakPolicy)
        _isEnabled = State(initialValue: block.isEnabled)
    }

    var body: some View {
        Form {
            Section("Name") {
                TextField("e.g. Wind Down", text: $name)
            }

            Section {
                DatePicker("From", selection: $from, displayedComponents: .hourAndMinute)
                DatePicker("To", selection: $to, displayedComponents: .hourAndMinute)
            } header: {
                Text("Schedule")
            } footer: {
                if isOvernight {
                    Label("Runs overnight — ends the next morning.", systemImage: "moon.stars")
                }
            }

            Section("Days") {
                DaySelector(selected: $days)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
            }

            Section("Apps Blocked") {
                NavigationLink {
                    AppCatalogPickerView(selected: $apps)
                } label: {
                    HStack {
                        Text("Choose apps")
                        Spacer()
                        Text(apps.isEmpty ? "None" : "\(apps.count)")
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section {
                Picker("Breaks Allowed", selection: $breakPolicy) {
                    ForEach(BreakPolicy.allCases) { policy in
                        Text(policy.title).tag(policy)
                    }
                }
            } header: {
                Text("Breaks")
            } footer: {
                Text(breakPolicy.detail)
            }

            Section {
                Toggle("Enabled", isOn: $isEnabled)
            }

            if mode.isEditing, let onDelete {
                Section {
                    Button("Delete Block", role: .destructive) {
                        onDelete()
                        dismiss()
                    }
                }
            }
        }
        .navigationTitle(mode.isEditing ? "Edit Block" : "New Block")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }
                    .disabled(!isValid)
            }
        }
    }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && !days.isEmpty
    }

    /// True when the "to" time is at or before "from", meaning the block spans midnight.
    private var isOvernight: Bool {
        let fromMinutes = TimeOfDay(date: from).hour * 60 + TimeOfDay(date: from).minute
        let toMinutes = TimeOfDay(date: to).hour * 60 + TimeOfDay(date: to).minute
        return toMinutes <= fromMinutes
    }

    private func save() {
        var block = original
        block.name = name.trimmingCharacters(in: .whitespaces)
        block.schedule = BlockSchedule(
            from: TimeOfDay(date: from),
            to: TimeOfDay(date: to),
            days: Weekday.allCases.filter { days.contains($0) }
        )
        block.blockedActivities = apps.sorted()
        block.breakPolicy = breakPolicy
        block.isEnabled = isEnabled
        block.updatedAt = Date()
        onSave(block)
        dismiss()
    }
}

// MARK: - Day selector

private struct DaySelector: View {
    @Binding var selected: Set<Weekday>

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Weekday.allCases) { day in
                let isOn = selected.contains(day)
                Button {
                    if isOn { selected.remove(day) } else { selected.insert(day) }
                } label: {
                    Text(day.shortLabel.prefix(1))
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                        .background(isOn ? Color.accentColor : Color(.secondarySystemBackground),
                                    in: Circle())
                        .foregroundStyle(isOn ? .white : .primary)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - App catalog picker

/// Multi-select over a sample catalog of apps. Stands in for FamilyActivityPicker.
struct AppCatalogPickerView: View {
    @Binding var selected: Set<String>

    private static let catalog = [
        "Instagram", "TikTok", "YouTube", "X (Twitter)", "Reddit",
        "Facebook", "Snapchat", "Netflix", "Safari", "Messages"
    ]

    var body: some View {
        List {
            ForEach(Self.catalog, id: \.self) { app in
                Button {
                    if selected.contains(app) { selected.remove(app) } else { selected.insert(app) }
                } label: {
                    HStack {
                        Text(app)
                            .foregroundStyle(.primary)
                        Spacer()
                        if selected.contains(app) {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.tint)
                        }
                    }
                }
            }
        }
        .navigationTitle("Apps Blocked")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("Create") {
    NavigationStack {
        BlockConfigView(mode: .create, onSave: { _ in })
    }
}

#Preview("Edit") {
    NavigationStack {
        BlockConfigView(mode: .edit(.draft()), onSave: { _ in }, onDelete: {})
    }
}
