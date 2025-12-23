import SwiftUI

struct SettingsView: View {
    @AppStorage("settings.theme") private var theme: ThemeOption = .system
    @AppStorage("settings.showAdultContent") private var showAdult: Bool = false
    @AppStorage("settings.haptics") private var haptics: Bool = true

    @AppStorage("settings.notifications.enabled") private var notificationsEnabled: Bool = true
    @AppStorage("settings.notifications.newCards") private var notifyNewCards: Bool = true
    @AppStorage("settings.notifications.favorites") private var notifyFavorites: Bool = false

    @AppStorage("settings.privacy.analytics") private var allowAnalytics: Bool = true
    @AppStorage("settings.privacy.crashReports") private var allowCrashes: Bool = true

    @AppStorage("settings.content.compactTags") private var compactTags: Bool = false
    @AppStorage("settings.content.tagIcons") private var showTagIcons: Bool = true

    @State private var showResetAlert = false
    @State private var showThemePreview = false

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Appearance
                sectionHeader("Appearance")
                CardSection {
                    PickerRow(
                        title: "Theme",
                        selectionTitle: theme.title,
                        systemImage: "circle.lefthalf.filled",
                        iconTint: .gray
                    ) {
                        Picker("", selection: $theme) {
                            ForEach(ThemeOption.allCases) { option in
                                Text(option.title).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.top, 4)
                    }
                }

                // Content
                sectionHeader("Content")
                CardSection {
                    ToggleRow(title: "Show 18+", isOn: $showAdult, systemImage: "exclamationmark.octagon.fill", iconTint: .red)

                    DividerRow()

                    ToggleRow(title: "Compact tags", isOn: $compactTags, systemImage: "tag.fill", iconTint: .purple)

                    DividerRow()

                    ToggleRow(title: "Show tag icons", isOn: $showTagIcons, systemImage: "tag.circle.fill", iconTint: .indigo)
                }

                // Haptics
                sectionHeader("Haptics")
                CardSection {
                    ToggleRow(title: "Haptics", isOn: $haptics, systemImage: "waveform.path", iconTint: .pink)
                }

                // Notifications
                sectionHeader("Notifications")
                CardSection {
                    ToggleRow(title: "Enable notifications", isOn: $notificationsEnabled, systemImage: "bell.fill", iconTint: .orange)

                    DividerRow()

                    ToggleRow(title: "New cards", isOn: $notifyNewCards, systemImage: "sparkles", iconTint: .yellow)
                        .disabled(!notificationsEnabled)
                        .opacity(notificationsEnabled ? 1 : 0.5)

                    DividerRow()

                    ToggleRow(title: "Favorites activity", isOn: $notifyFavorites, systemImage: "heart.circle.fill", iconTint: .pink)
                        .disabled(!notificationsEnabled)
                        .opacity(notificationsEnabled ? 1 : 0.5)
                }

                // Privacy
                sectionHeader("Privacy")
                CardSection {
                    ToggleRow(title: "Share analytics", isOn: $allowAnalytics, systemImage: "chart.bar.fill", iconTint: .blue)

                    DividerRow()

                    ToggleRow(title: "Share crash reports", isOn: $allowCrashes, systemImage: "bandage.fill", iconTint: .red)
                }

                // Actions
                CardSection {
                    ButtonRow(
                        title: "Preview theme",
                        systemImage: "eye.fill",
                        iconTint: .teal
                    ) {
                        showThemePreview = true
                    }

                    DividerRow()

                    ButtonRowDestructive(
                        title: "Reset to defaults",
                        systemImage: "arrow.counterclockwise",
                        iconTint: .red
                    ) {
                        showResetAlert = true
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 24)
        }
        .background(appBackground.ignoresSafeArea())
        .navigationTitle("Settings")
        .alert("Reset settings?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                resetToDefaults()
            }
        } message: {
            Text("This will restore all settings to their default values.")
        }
        .sheet(isPresented: $showThemePreview) {
            ThemePreview(theme: theme)
        }
    }

    private func resetToDefaults() {
        theme = .system
        showAdult = false
        haptics = true

        notificationsEnabled = true
        notifyNewCards = true
        notifyFavorites = false

        allowAnalytics = true
        allowCrashes = true

        compactTags = false
        showTagIcons = true
    }

    // MARK: - Background

    private var appBackground: LinearGradient {
        if colorScheme == .light {
            return LinearGradient(
                colors: [Color(.systemGroupedBackground), Color(.secondarySystemBackground)],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            return LinearGradient(
                colors: [Color(red: 0.08, green: 0.08, blue: 0.1), Color(red: 0.05, green: 0.05, blue: 0.08)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    // MARK: - Section header

    @ViewBuilder
    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
            Spacer()
        }
        .padding(.horizontal, 4)
    }
}

// MARK: - Card container

private struct CardSection<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.white.opacity(colorScheme == .dark ? 0.08 : 0.12), lineWidth: 0.7)
        )
        .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.35 : 0.12), radius: 16, x: 0, y: 8)
    }

    private var cardBackground: some ShapeStyle {
        if colorScheme == .light {
            return AnyShapeStyle(.thinMaterial)
        } else {
            return AnyShapeStyle(
                LinearGradient(
                    colors: [Color.white.opacity(0.06), Color.white.opacity(0.03)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }
}

// MARK: - Rows & elements

private struct RowBase: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
    }
}

private struct DividerRow: View {
    var body: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.08))
            .frame(height: 0.6)
            .padding(.leading, 58)
    }
}

private struct IconBadge: View {
    let systemImage: String
    let tint: Color

    var body: some View {
        ZStack {
            Circle()
                .fill(tint.opacity(0.2))
            Image(systemName: systemImage)
                .foregroundStyle(tint)
        }
        .frame(width: 34, height: 34)
    }
}

private struct ToggleRow: View {
    let title: String
    @Binding var isOn: Bool
    let systemImage: String
    let iconTint: Color

    var body: some View {
        HStack(spacing: 12) {
            IconBadge(systemImage: systemImage, tint: iconTint)
            Text(title)
                .foregroundStyle(.primary)
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
        .modifier(RowBase())
    }
}

private struct ButtonRow: View {
    let title: String
    let systemImage: String
    let iconTint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                IconBadge(systemImage: systemImage, tint: iconTint)
                Text(title)
                    .foregroundStyle(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .modifier(RowBase())
        }
        .buttonStyle(.plain)
    }
}

private struct ButtonRowDestructive: View {
    let title: String
    let systemImage: String
    let iconTint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                IconBadge(systemImage: systemImage, tint: iconTint)
                Text(title)
                    .foregroundStyle(.red)
                Spacer()
            }
            .modifier(RowBase())
        }
        .buttonStyle(.plain)
    }
}

private struct PickerRow<Content: View>: View {
    let title: String
    let selectionTitle: String
    let systemImage: String
    let iconTint: Color
    @ViewBuilder let picker: Content

    init(title: String, selectionTitle: String, systemImage: String, iconTint: Color, @ViewBuilder picker: () -> Content) {
        self.title = title
        self.selectionTitle = selectionTitle
        self.systemImage = systemImage
        self.iconTint = iconTint
        self.picker = picker()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                IconBadge(systemImage: systemImage, tint: iconTint)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .foregroundStyle(.primary)
                    Text(selectionTitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .modifier(RowBase())

            // Content picker (segmented)
            HStack {
                Spacer(minLength: 58) // align with text start under icon
                picker
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 12)
        }
    }
}

// MARK: - Theme preview (unchanged logic but styled sheet)

private struct ThemePreview: View {
    let theme: ThemeOption

    var body: some View {
        ZStack {
            background.ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Theme preview")
                    .font(.title).bold()
                    .foregroundColor(foreground)
                RoundedRectangle(cornerRadius: 24)
                    .fill(cardBackground)
                    .frame(height: 160)
                    .overlay(
                        VStack {
                            Text("Card")
                                .foregroundColor(foreground)
                            Text(theme.title)
                                .foregroundColor(foreground.opacity(0.8))
                        }
                    )
                Spacer()
            }
            .padding()
        }
    }

    private var background: Color {
        switch theme {
        case .system, .dark:
            return Color(red: 0.1, green: 0.1, blue: 0.11)
        case .light:
            return Color(.systemBackground)
        }
    }

    private var cardBackground: Color {
        switch theme {
        case .system, .dark:
            return Color.white.opacity(0.1)
        case .light:
            return Color.black.opacity(0.05)
        }
    }

    private var foreground: Color {
        switch theme {
        case .system, .dark:
            return .white
        case .light:
            return .primary
        }
    }
}

#Preview {
    NavigationStack { SettingsView() }
}
