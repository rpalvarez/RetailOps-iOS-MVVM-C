import Foundation

struct MockRetailAPIService: RetailAPIService {
    func authenticate(email: String, password: String) async throws -> Session {
        try await Task.sleep(for: .milliseconds(350))
        guard email.contains("@"), password.count >= 4 else { throw AppError.invalidCredentials }
        return Session(token: "demo-token", displayName: "Store Manager")
    }

    func fetchProducts() async throws -> [Product] {
        try await Task.sleep(for: .milliseconds(450))
        return Self.products
    }

    func fetchOrders() async throws -> [Order] {
        try await Task.sleep(for: .milliseconds(350))
        return [Order(id: UUID(), customerName: "Mika Santos", itemCount: 3, total: 84.50, status: .incoming, createdAt: .now)]
    }

    func update(orderID: UUID, status: Order.Status) async throws -> Order {
        try await Task.sleep(for: .milliseconds(250))
        return Order(id: orderID, customerName: "Mika Santos", itemCount: 3, total: 84.50, status: status, createdAt: .now)
    }

    static let products = [
        Product(id: UUID(), sku: "PAN-001", name: "Sourdough Loaf", details: "Naturally leavened, baked each morning.", price: 8.50, stock: 12),
        Product(id: UUID(), sku: "COF-014", name: "Single-Origin Coffee", details: "Medium roast whole beans, 250 g.", price: 14, stock: 4),
        Product(id: UUID(), sku: "JAM-008", name: "Mango Preserve", details: "Small-batch local mango preserve.", price: 6.75, stock: 0)
    ]
}

struct MockOrderSocketService: OrderSocketService {
    func updates() -> AsyncStream<Order> {
        AsyncStream { continuation in
            let task = Task {
                for index in 1...3 {
                    try? await Task.sleep(for: .seconds(8))
                    guard !Task.isCancelled else { break }
                    continuation.yield(Order(id: UUID(), customerName: "Walk-in #\(100 + index)", itemCount: index, total: Decimal(index * 18), status: .incoming, createdAt: .now))
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}

