import SwiftUI

struct InventoryView: View {
    @StateObject var viewModel: InventoryViewModel
    let onSelect: (Product) -> Void

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.products.isEmpty { ProgressView("Loading inventory…") }
            else if let error = viewModel.errorMessage, viewModel.products.isEmpty {
                ContentUnavailableView("Inventory unavailable", systemImage: "wifi.exclamationmark", description: Text(error))
                    .overlay(alignment: .bottom) { Button("Retry") { Task { await viewModel.load(forceRefresh: true) } }.buttonStyle(.borderedProminent) }
            } else {
                List(viewModel.visibleProducts) { product in
                    Button { onSelect(product) } label: {
                        HStack { VStack(alignment: .leading) { Text(product.name).font(.headline); Text(product.sku).font(.caption).foregroundStyle(.secondary) }; Spacer(); StockBadge(stock: product.stock) }
                    }.foregroundStyle(.primary)
                }.refreshable { await viewModel.load(forceRefresh: true) }
            }
        }
        .searchable(text: $viewModel.query, prompt: "Name or SKU")
        .navigationTitle("Inventory")
        .task { if viewModel.products.isEmpty { await viewModel.load() } }
    }
}

struct ProductDetailView: View {
    let product: Product
    var body: some View {
        List {
            Section { Text(product.details); LabeledContent("SKU", value: product.sku); LabeledContent("Price", value: product.price, format: .currency(code: "USD")); LabeledContent("In stock", value: "\(product.stock)") }
        }.navigationTitle(product.name).navigationBarTitleDisplayMode(.inline)
    }
}

private struct StockBadge: View {
    let stock: Int
    var body: some View { Text(stock == 0 ? "Out" : "\(stock) left").font(.caption.bold()).padding(6).background(stock < 5 ? Color.orange.opacity(0.2) : Color.green.opacity(0.2), in: Capsule()) }
}

