import XCTest
@testable import RetailOps

@MainActor
final class ViewModelTests: XCTestCase {
    func testSignInReportsSuccessAndCallsRepository() async {
        let repository = AuthenticationRepositorySpy()
        let subject = AuthenticationViewModel(repository: repository)
        subject.email = "manager@example.com"; subject.password = "secret"
        let succeeded = await subject.signIn()
        XCTAssertTrue(succeeded)
        XCTAssertEqual(repository.signInCalls, 1)
        XCTAssertNil(subject.errorMessage)
    }

    func testSignInExposesFriendlyError() async {
        let repository = AuthenticationRepositorySpy(); repository.result = .failure(AppError.invalidCredentials)
        let subject = AuthenticationViewModel(repository: repository)
        let succeeded = await subject.signIn()
        XCTAssertFalse(succeeded)
        XCTAssertEqual(subject.errorMessage, AppError.invalidCredentials.errorDescription)
    }

    func testInventoryLoadsProducts() async {
        let product = Product(id: UUID(), sku: "T-1", name: "Tea", details: "", price: 3, stock: 2)
        let subject = InventoryViewModel(repository: ProductRepositoryStub(result: .success([product])))
        await subject.load()
        XCTAssertEqual(subject.products, [product])
        XCTAssertFalse(subject.isLoading)
    }
}
