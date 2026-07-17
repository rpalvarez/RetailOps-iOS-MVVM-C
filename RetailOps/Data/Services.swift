import Foundation

struct URLSessionRetailAPIService: RetailAPIService {
    let baseURL: URL
    let session: URLSession

    init(baseURL: URL, session: URLSession = .shared) { self.baseURL = baseURL; self.session = session }

    func authenticate(email: String, password: String) async throws -> Session {
        try await request("auth/login", method: "POST", body: ["email": email, "password": password])
    }
    func fetchProducts() async throws -> [Product] { try await request("products") }
    func fetchOrders() async throws -> [Order] { try await request("orders") }
    func update(orderID: UUID, status: Order.Status) async throws -> Order {
        try await request("orders/\(orderID.uuidString)", method: "PATCH", body: ["status": status.rawValue])
    }

    private func request<T: Decodable>(_ path: String, method: String = "GET", body: [String: String]? = nil) async throws -> T {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let body { request.httpBody = try JSONEncoder().encode(body) }
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse, 200..<300 ~= http.statusCode else { throw AppError.server("The server rejected the request.") }
            return try JSONDecoder.retail.decode(T.self, from: data)
        } catch let error as AppError { throw error }
        catch { throw AppError.networkUnavailable }
    }
}

struct URLSessionOrderSocketService: OrderSocketService {
    let url: URL
    let session: URLSession

    init(url: URL, session: URLSession = .shared) { self.url = url; self.session = session }

    func updates() -> AsyncStream<Order> {
        AsyncStream { continuation in
            let task = Task {
                let socket = session.webSocketTask(with: url)
                socket.resume()
                defer { socket.cancel(with: .goingAway, reason: nil) }
                while !Task.isCancelled {
                    do {
                        let message = try await socket.receive()
                        guard case .data(let data) = message else { continue }
                        continuation.yield(try JSONDecoder.retail.decode(Order.self, from: data))
                    } catch { break }
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}

extension JSONDecoder {
    static var retail: JSONDecoder { let decoder = JSONDecoder(); decoder.dateDecodingStrategy = .iso8601; return decoder }
}

