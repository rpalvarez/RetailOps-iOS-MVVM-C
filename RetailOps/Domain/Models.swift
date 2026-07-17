import Foundation

struct Product: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let sku: String
    let name: String
    let details: String
    let price: Decimal
    let stock: Int
}

struct Order: Identifiable, Codable, Hashable, Sendable {
    enum Status: String, Codable, CaseIterable, Sendable { case incoming, accepted, preparing, ready, completed, cancelled }
    let id: UUID
    let customerName: String
    let itemCount: Int
    let total: Decimal
    var status: Status
    let createdAt: Date
}

struct Session: Codable, Equatable, Sendable { let token: String; let displayName: String }

enum AppError: LocalizedError, Equatable {
    case invalidCredentials
    case networkUnavailable
    case server(String)
    case persistence(String)

    var errorDescription: String? {
        switch self {
        case .invalidCredentials: "Check your email and password."
        case .networkUnavailable: "You appear to be offline. Showing saved inventory when available."
        case .server(let message), .persistence(let message): message
        }
    }
}

