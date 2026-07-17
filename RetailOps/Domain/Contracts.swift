import Foundation

protocol RetailAPIService: Sendable {
    func authenticate(email: String, password: String) async throws -> Session
    func fetchProducts() async throws -> [Product]
    func fetchOrders() async throws -> [Order]
    func update(orderID: UUID, status: Order.Status) async throws -> Order
}

protocol OrderSocketService: Sendable { func updates() -> AsyncStream<Order> }
protocol ProductPersistence: Sendable {
    func loadProducts() async throws -> [Product]
    func saveProducts(_ products: [Product]) async throws
}
protocol AuthenticationRepository: Sendable { func signIn(email: String, password: String) async throws -> Session }
protocol ProductRepository: Sendable { func products(forceRefresh: Bool) async throws -> [Product] }
protocol OrderRepository: Sendable {
    func orders() async throws -> [Order]
    func liveUpdates() -> AsyncStream<Order>
    func update(_ order: Order, to status: Order.Status) async throws -> Order
}
protocol PreferencesStore: AnyObject {
    var notificationsEnabled: Bool { get set }
    var lowStockAlertsEnabled: Bool { get set }
}

