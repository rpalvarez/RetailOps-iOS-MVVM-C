import SwiftUI

struct SettingsView: View {
    @State private var notifications: Bool
    @State private var lowStock: Bool
    private let store: PreferencesStore
    private let onSignOut: (() -> Void)?

    init(store: PreferencesStore, onSignOut: (() -> Void)? = nil) {
        self.store = store; self.onSignOut = onSignOut
        _notifications = State(initialValue: store.notificationsEnabled)
        _lowStock = State(initialValue: store.lowStockAlertsEnabled)
    }
    var body: some View {
        Form {
            Section("Notifications") {
                Toggle("Incoming orders", isOn: $notifications).onChange(of: notifications) { _, value in store.notificationsEnabled = value }
                Toggle("Low-stock alerts", isOn: $lowStock).onChange(of: lowStock) { _, value in store.lowStockAlertsEnabled = value }
            }
            Section("About") { LabeledContent("Environment", value: "Mock-first demo"); LabeledContent("Version", value: "1.0") }
            if let onSignOut { Button("Sign Out", role: .destructive, action: onSignOut) }
        }.navigationTitle("Settings")
    }
}

