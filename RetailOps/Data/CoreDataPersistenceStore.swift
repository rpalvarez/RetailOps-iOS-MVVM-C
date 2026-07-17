import CoreData

final class CoreDataPersistenceStore: @unchecked Sendable, ProductPersistence {
    private let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        let model = NSManagedObjectModel()
        let entity = NSEntityDescription(); entity.name = "CachedProduct"; entity.managedObjectClassName = "NSManagedObject"
        entity.properties = [
            Self.attribute("id", .UUIDAttributeType), Self.attribute("sku", .stringAttributeType),
            Self.attribute("name", .stringAttributeType), Self.attribute("details", .stringAttributeType),
            Self.attribute("price", .decimalAttributeType), Self.attribute("stock", .integer64AttributeType)
        ]
        model.entities = [entity]
        container = NSPersistentContainer(name: "RetailOps", managedObjectModel: model)
        if inMemory { container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null") }
        container.loadPersistentStores { _, error in precondition(error == nil, "Core Data failed: \(error!)") }
    }

    func loadProducts() async throws -> [Product] {
        try await container.performBackgroundTask { context in
            try context.fetch(NSFetchRequest<NSManagedObject>(entityName: "CachedProduct")).compactMap {
                guard let id = $0.value(forKey: "id") as? UUID,
                      let sku = $0.value(forKey: "sku") as? String,
                      let name = $0.value(forKey: "name") as? String,
                      let details = $0.value(forKey: "details") as? String,
                      let price = $0.value(forKey: "price") as? Decimal else { return nil }
                return Product(id: id, sku: sku, name: name, details: details, price: price, stock: Int($0.value(forKey: "stock") as? Int64 ?? 0))
            }
        }
    }

    func saveProducts(_ products: [Product]) async throws {
        try await container.performBackgroundTask { context in
            try context.execute(NSBatchDeleteRequest(fetchRequest: NSFetchRequest(entityName: "CachedProduct")))
            for product in products {
                let object = NSEntityDescription.insertNewObject(forEntityName: "CachedProduct", into: context)
                object.setValuesForKeys(["id": product.id, "sku": product.sku, "name": product.name, "details": product.details, "price": product.price, "stock": product.stock])
            }
            try context.save()
        }
    }

    private static func attribute(_ name: String, _ type: NSAttributeType) -> NSAttributeDescription {
        let attribute = NSAttributeDescription(); attribute.name = name; attribute.attributeType = type; return attribute
    }
}

