import SwiftUI

struct ProfileView: View {
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ProfileHeader(
                        name: "Your Name",
                        email: "you@example.com"
                    )
                }

                Section {
                    NavigationLink {
                        IntegrationsView()
                    } label: {
                        SettingRow(
                            title: "Integrations",
                            systemImage: "square.grid.2x2.fill",
                            tint: .blue
                        )
                    }

                    NavigationLink {
                        SettingsGroupStub(title: "Preferences")
                    } label: {
                        SettingRow(
                            title: "Preferences",
                            systemImage: "slider.horizontal.3",
                            tint: .gray
                        )
                    }

                    NavigationLink {
                        SettingsGroupStub(title: "Customizations")
                    } label: {
                        SettingRow(
                            title: "Customizations",
                            systemImage: "paintbrush.fill",
                            tint: .purple
                        )
                    }

                    NavigationLink {
                        SettingsGroupStub(title: "Pin Code Protection")
                    } label: {
                        SettingRow(
                            title: "Pin Code Protection",
                            systemImage: "lock.fill",
                            tint: .green
                        )
                    }
                }

                Section {
                    Button(role: .destructive) {
                        // TODO: hook up sign out
                    } label: {
                        Text("Sign Out")
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                }
            }
            .navigationTitle("Profile")
        }
    }
}

// MARK: - Components

private struct ProfileHeader: View {
    let name: String
    let email: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .frame(width: 60, height: 60)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.headline)
                Text(email)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

private struct SettingRow: View {
    let title: String
    let systemImage: String
    let tint: Color

    var body: some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(tint, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
    }
}

// MARK: - Stub destinations

private struct SettingsGroupStub: View {
    let title: String

    var body: some View {
        Form {
            Section {
                Text("\(title) settings coming soon.")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(title)
    }
}

#Preview {
    ProfileView()
        .environment(IntegrationStore())
}
