import XCTest
@testable import RetailOps

@MainActor
final class CoordinatorTests: XCTestCase {
    private func makeSubject() -> AppCoordinator {
        let api = APIServiceStub()
        return AppCoordinator(container: AppContainer(
            authenticationRepository: DefaultAuthenticationRepository(api: api),
            productRepository: DefaultProductRepository(api: api, persistence: ProductPersistenceSpy()),
            orderRepository: DefaultOrderRepository(api: api, socket: MockOrderSocketService()),
            preferences: PreferencesStoreStub()
        ))
    }

    func testProductNavigationAddsRoute() {
        let subject = makeSubject()
        subject.showProduct(Product(id: UUID(), sku: "1", name: "Item", details: "", price: 1, stock: 1))
        XCTAssertEqual(subject.path.count, 1)
    }

    func testSignOutClearsNavigationAndSession() {
        let subject = makeSubject(); subject.isAuthenticated = true; subject.showSettings()
        subject.signOut()
        XCTAssertFalse(subject.isAuthenticated)
        XCTAssertEqual(subject.path.count, 0)
    }
}

