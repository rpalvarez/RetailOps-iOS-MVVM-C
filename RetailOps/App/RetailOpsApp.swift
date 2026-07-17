import SwiftUI

@main
struct RetailOpsApp: App {
    @StateObject private var coordinator: AppCoordinator

    init() {
        let container = AppContainer.live()
        _coordinator = StateObject(wrappedValue: AppCoordinator(container: container))
    }

    var body: some Scene {
        WindowGroup { coordinator.rootView() }
    }
}

