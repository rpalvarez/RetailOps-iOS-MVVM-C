import XCTest
@testable import RetailOps

final class RepositoryTests: XCTestCase {
    func testProductRepositoryFetchesAndPersistsRemoteProducts() async throws {
        let product = Product(id: UUID(), sku: "C-1", name: "Coffee", details: "", price: 4, stock: 8)
        let persistence = ProductPersistenceSpy()
        let subject = DefaultProductRepository(api: APIServiceStub(products: [product]), persistence: persistence)
        let result = try await subject.products(forceRefresh: true)
        XCTAssertEqual(result, [product])
        let stored = await persistence.stored
        XCTAssertEqual(stored, [product])
    }

    func testMockServiceRejectsInvalidCredentials() async {
        do { _ = try await MockRetailAPIService().authenticate(email: "bad", password: "x"); XCTFail("Expected an error") }
        catch { XCTAssertEqual(error as? AppError, .invalidCredentials) }
    }
}

