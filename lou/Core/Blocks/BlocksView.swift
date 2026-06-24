import SwiftUI

struct BlocksView: View {
    // Sample data until blocks are persisted / loaded from a store.
    @State private var blocks: [AppBlock] = AppBlock.samples
    @State private var isCreating = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(blocks) { block in
                        NavigationLink {
                            BlockConfigView(
                                mode: .edit(block),
                                onSave: { update($0) },
                                onDelete: { delete(block) }
                            )
                        } label: {
                            BlockRow(block: block)
                        }
                    }
                } footer: {
                    Text("Group apps into a block with a schedule, days, and a break policy.")
                }
            }
            .navigationTitle("Blocks")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isCreating = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isCreating) {
                NavigationStack {
                    BlockConfigView(mode: .create, onSave: { blocks.append($0) })
                }
            }
        }
    }

    private func update(_ block: AppBlock) {
        if let index = blocks.firstIndex(where: { $0.id == block.id }) {
            blocks[index] = block
        }
    }

    private func delete(_ block: AppBlock) {
        blocks.removeAll { $0.id == block.id }
    }
}

// MARK: - Components

private struct BlockRow: View {
    let block: AppBlock

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "rectangle.stack.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(.indigo, in: RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(block.name)
                    .font(.headline)
                Text("\(block.blockedActivities.count) apps blocked")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(block.isEnabled ? "On" : "Off")
                .font(.caption.weight(.semibold))
                .foregroundStyle(block.isEnabled ? .green : .secondary)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Sample data

private extension AppBlock {
    static let samples: [AppBlock] = [
        AppBlock(
            id: UUID(),
            name: "Wind Down",
            schedule: BlockSchedule(
                from: TimeOfDay(hour: 22, minute: 0),
                to: TimeOfDay(hour: 7, minute: 0),
                days: Weekday.allCases
            ),
            blockedActivities: ["Instagram", "TikTok", "YouTube"],
            breakPolicy: .none,
            passthrough: Placeholder(),
            settings: Placeholder(),
            isEnabled: true,
            createdAt: Date(),
            updatedAt: Date()
        ),
        AppBlock(
            id: UUID(),
            name: "Work Time",
            schedule: BlockSchedule(
                from: TimeOfDay(hour: 9, minute: 0),
                to: TimeOfDay(hour: 17, minute: 0),
                days: [.monday, .tuesday, .wednesday, .thursday, .friday]
            ),
            blockedActivities: ["X (Twitter)", "Reddit"],
            breakPolicy: .easy,
            passthrough: Placeholder(),
            settings: Placeholder(),
            isEnabled: false,
            createdAt: Date(),
            updatedAt: Date()
        )
    ]
}

#Preview {
    BlocksView()
}
