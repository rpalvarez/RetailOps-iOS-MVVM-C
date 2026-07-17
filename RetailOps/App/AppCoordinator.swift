import SwiftUI

enum AppRoute: Hashable {
    case product(Product)
    case manageOrder(Order)
    case settings
}

@MainActor
final class AppCoordinator: ObservableObject {
    @Published var path = NavigationPath()
    @Published var isAuthenticated = false
    let container: AppContainer

    init(container: AppContainer) { self.container = container }

    func showProduct(_ product: Product) { path.append(AppRoute.product(product)) }
    func manage(_ order: Order) { path.append(AppRoute.manageOrder(order)) }
    func showSettings() { path.append(AppRoute.settings) }
    func signOut() { path = NavigationPath(); isAuthenticated = false }

    @ViewBuilder func rootView() -> some View {
        if isAuthenticated {
            NavigationStack(path: Binding(get: { self.path }, set: { self.path = $0 })) {
                DashboardView(coordinator: self)
                    .navigationDestination(for: AppRoute.self) { route in
                        switch route {
                        case .product(let product): ProductDetailView(product: product)
                        case .manageOrder(let order):
                            OrderManagementView(viewModel: OrderManagementViewModel(order: order, repository: self.container.orderRepository))
                        case .settings: SettingsView(store: self.container.preferences)
                        }
                    }
            }
        } else {
            AuthenticationView(viewModel: AuthenticationViewModel(repository: self.container.authenticationRepository)) {
                self.isAuthenticated = true
            }
        }
    }
}
