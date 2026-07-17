import Combine
import Foundation

@MainActor
final class InventoryViewModel: ObservableObject {
    @Published private(set) var products: [Product] = []
    @Published private(set) var visibleProducts: [Product] = []
    @Published var query = ""
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    private let repository: ProductRepository
    private var cancellables = Set<AnyCancellable>()

    init(repository: ProductRepository) {
        self.repository = repository
        $query.debounce(for: .milliseconds(250), scheduler: RunLoop.main)
            .combineLatest($products)
            .map { query, products in query.isEmpty ? products : products.filter { $0.name.localizedCaseInsensitiveContains(query) || $0.sku.localizedCaseInsensitiveContains(query) } }
            .assign(to: &$visibleProducts)
    }

    func load(forceRefresh: Bool = false) async {
        isLoading = true; errorMessage = nil
        defer { isLoading = false }
        do { products = try await repository.products(forceRefresh: forceRefresh) }
        catch { errorMessage = (error as? LocalizedError)?.errorDescription ?? "Inventory could not be loaded." }
    }
}

