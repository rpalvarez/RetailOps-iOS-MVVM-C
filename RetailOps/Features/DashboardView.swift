import SwiftUI

struct DashboardView: View {
    @ObservedObject var coordinator: AppCoordinator
    var body: some View {
        TabView {
            InventoryView(viewModel: InventoryViewModel(repository: coordinator.container.productRepository), onSelect: coordinator.showProduct)
                .tabItem { Label("Inventory", systemImage: "shippingbox") }
            OrdersView(viewModel: OrdersViewModel(repository: coordinator.container.orderRepository), onSelect: coordinator.manage)
                .tabItem { Label("Orders", systemImage: "bolt.horizontal.circle") }
            SettingsView(store: coordinator.container.preferences, onSignOut: coordinator.signOut)
                .tabItem { Label("Settings", systemImage: "gear") }
        }
    }
}

