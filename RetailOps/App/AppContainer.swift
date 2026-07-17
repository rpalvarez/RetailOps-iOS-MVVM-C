import Foundation

@MainActor
final class AppContainer {
    let authenticationRepository: AuthenticationRepository
    let productRepository: ProductRepository
    let orderRepository: OrderRepository
    let preferences: PreferencesStore

    init(
        authenticationRepository: AuthenticationRepository,
        productRepository: ProductRepository,
        orderRepository: OrderRepository,
        preferences: PreferencesStore
    ) {
        self.authenticationRepository = authenticationRepository
        self.productRepository = productRepository
        self.orderRepository = orderRepository
        self.preferences = preferences
    }

    static func live() -> AppContainer {
        let api = MockRetailAPIService()
        let persistence = CoreDataPersistenceStore()
        return AppContainer(
            authenticationRepository: DefaultAuthenticationRepository(api: api),
            productRepository: DefaultProductRepository(api: api, persistence: persistence),
            orderRepository: DefaultOrderRepository(api: api, socket: MockOrderSocketService()),
            preferences: UserDefaultsPreferencesStore()
        )
    }
}

