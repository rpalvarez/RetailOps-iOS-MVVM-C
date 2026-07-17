import Foundation

@MainActor
final class OrdersViewModel: ObservableObject {
    @Published private(set) var orders: [Order] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    private let repository: OrderRepository

    init(repository: OrderRepository) { self.repository = repository }

    func start() async {
        isLoading = true
        do { orders = try await repository.orders() } catch { errorMessage = error.localizedDescription }
        isLoading = false
        for await order in repository.liveUpdates() { orders.insert(order, at: 0) }
    }

    func retry() async { errorMessage = nil; await start() }
}

@MainActor
final class OrderManagementViewModel: ObservableObject {
    @Published private(set) var order: Order
    @Published private(set) var isSaving = false
    @Published private(set) var errorMessage: String?
    private let repository: OrderRepository

    init(order: Order, repository: OrderRepository) { self.order = order; self.repository = repository }
    func advance() async {
        let flow: [Order.Status] = [.incoming, .accepted, .preparing, .ready, .completed]
        guard let index = flow.firstIndex(of: order.status), index + 1 < flow.count else { return }
        isSaving = true; defer { isSaving = false }
        do { order = try await repository.update(order, to: flow[index + 1]) }
        catch { errorMessage = error.localizedDescription }
    }
}

