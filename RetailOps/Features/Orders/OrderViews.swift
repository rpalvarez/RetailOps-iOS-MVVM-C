import SwiftUI

struct OrdersView: View {
    @StateObject var viewModel: OrdersViewModel
    let onSelect: (Order) -> Void
    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.orders.isEmpty { ProgressView("Connecting to live orders…") }
            else if let error = viewModel.errorMessage, viewModel.orders.isEmpty { ContentUnavailableView("Orders unavailable", systemImage: "bolt.slash", description: Text(error)).overlay(alignment: .bottom) { Button("Retry") { Task { await viewModel.retry() } } } }
            else { List(viewModel.orders) { order in Button { onSelect(order) } label: { VStack(alignment: .leading) { HStack { Text(order.customerName).font(.headline); Spacer(); Text(order.status.rawValue.capitalized).font(.caption.bold()) }; Text("\(order.itemCount) items · \(order.total.formatted(.currency(code: "USD")))").foregroundStyle(.secondary) } }.foregroundStyle(.primary) } }
        }.navigationTitle("Live Orders").task { if viewModel.orders.isEmpty { await viewModel.start() } }
    }
}

struct OrderManagementView: View {
    @StateObject var viewModel: OrderManagementViewModel
    var body: some View {
        Form {
            Section("Order") { LabeledContent("Customer", value: viewModel.order.customerName); LabeledContent("Status", value: viewModel.order.status.rawValue.capitalized); LabeledContent("Total", value: viewModel.order.total, format: .currency(code: "USD")) }
            if let error = viewModel.errorMessage { Text(error).foregroundStyle(.red) }
            Button(viewModel.order.status == .completed ? "Completed" : "Advance order") { Task { await viewModel.advance() } }.disabled(viewModel.isSaving || viewModel.order.status == .completed).hapticFeedback()
        }.navigationTitle("Manage Order")
    }
}

