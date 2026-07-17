import Foundation

final class UserDefaultsPreferencesStore: PreferencesStore, ObservableObject {
    private let defaults: UserDefaults
    init(defaults: UserDefaults = .standard) { self.defaults = defaults }
    var notificationsEnabled: Bool { get { defaults.bool(forKey: "notifications") } set { defaults.set(newValue, forKey: "notifications"); objectWillChange.send() } }
    var lowStockAlertsEnabled: Bool { get { defaults.bool(forKey: "lowStock") } set { defaults.set(newValue, forKey: "lowStock"); objectWillChange.send() } }
}

