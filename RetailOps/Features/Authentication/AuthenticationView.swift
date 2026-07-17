import SwiftUI

struct AuthenticationView: View {
    @StateObject var viewModel: AuthenticationViewModel
    let onAuthenticated: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("RetailOps Demo") {
                    TextField("Email", text: $viewModel.email).textInputAutocapitalization(.never).keyboardType(.emailAddress)
                    SecureField("Password", text: $viewModel.password)
                }
                if let error = viewModel.errorMessage { Text(error).foregroundStyle(.red).accessibilityIdentifier("auth.error") }
                Button { Task { if await viewModel.signIn() { onAuthenticated() } } } label: {
                    HStack { Spacer(); if viewModel.isLoading { ProgressView() } else { Text("Sign In") }; Spacer() }
                }.disabled(viewModel.isLoading).accessibilityIdentifier("auth.signIn")
            }
            .navigationTitle("Welcome")
        }
    }
}

