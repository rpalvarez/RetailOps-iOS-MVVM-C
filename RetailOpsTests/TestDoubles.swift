import Foundation
@testable import RetailOps

final class AuthenticationRepositorySpy: @unchecked Sendable, AuthenticationRepository {
    var result: Result<Session, Error> = .success(Session(token: "token", displayName: "Tester"))
    private(set) var signInCalls = 0
    func signIn(email: String, password: String) async throws -> Session { signInCalls += 1; return try result.get() }
}

final class ProductRepositoryStub: @unchecked Sendable, ProductRepository {
    var result: Result<[Product], Error>
    init(result: Result<[Product], Error>) { self.result = result }
    func products(forceRefresh: Bool) async throws -> [Product] { try result.get() }
}

struct APIServiceStub: RetailAPIService {
    var products: [Product] = []
    func authenticate(email: String, password: String) async throws -> Session { Session(token: "t", displayName: email) }
    func fetchProducts() async throws -> [Product] { products }
    func fetchOrders() async throws -> [Order] { [] }
    func update(orderID: UUID, status: Order.Status) async throws -> Order { Order(id: orderID, customerName: "Test", itemCount: 1, total: 1, status: status, createdAt: .now) }
}

actor ProductPersistenceSpy: ProductPersistence {
    var stored: [Product]
    init(stored: [Product] = []) { self.stored = stored }
    func loadProducts() async throws -> [Product] { stored }
    func saveProducts(_ products: [Product]) async throws { stored = products }
}

final class PreferencesStoreStub: PreferencesStore {
    var notificationsEnabled = false
    var lowStockAlertsEnabled = false
}

