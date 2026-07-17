import Foundation

struct DefaultAuthenticationRepository: AuthenticationRepository {
    let api: RetailAPIService
    func signIn(email: String, password: String) async throws -> Session { try await api.authenticate(email: email, password: password) }
}

actor DefaultProductRepository: ProductRepository {
    let api: RetailAPIService
    let persistence: ProductPersistence

    init(api: RetailAPIService, persistence: ProductPersistence) { self.api = api; self.persistence = persistence }

    func products(forceRefresh: Bool) async throws -> [Product] {
        if !forceRefresh, let cached = try? await persistence.loadProducts(), !cached.isEmpty { return cached }
        do {
            let products = try await api.fetchProducts()
            try? await persistence.saveProducts(products)
            return products
        } catch {
            let cached = try await persistence.loadProducts()
            if !cached.isEmpty { return cached }
            throw error
        }
    }
}

struct DefaultOrderRepository: OrderRepository {
    let api: RetailAPIService
    let socket: OrderSocketService
    func orders() async throws -> [Order] { try await api.fetchOrders() }
    func liveUpdates() -> AsyncStream<Order> { socket.updates() }
    func update(_ order: Order, to status: Order.Status) async throws -> Order { try await api.update(orderID: order.id, status: status) }
}

