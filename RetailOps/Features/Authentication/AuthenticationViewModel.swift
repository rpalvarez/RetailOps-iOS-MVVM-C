import Foundation

@MainActor
final class AuthenticationViewModel: ObservableObject {
    @Published var email = "manager@demo.shop"
    @Published var password = "demo"
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    private let repository: AuthenticationRepository

    init(repository: AuthenticationRepository) { self.repository = repository }

    func signIn() async -> Bool {
        isLoading = true; errorMessage = nil
        defer { isLoading = false }
        do { _ = try await repository.signIn(email: email, password: password); return true }
        catch { errorMessage = (error as? LocalizedError)?.errorDescription ?? "Sign-in failed."; return false }
    }
}

