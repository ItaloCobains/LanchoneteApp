import Testing
import Foundation
import SwiftData
@testable import LanchoneteApp

@Suite(.serialized)
struct ProductTests {
    @Test func createProductWithValidAttributes() {
        let product = Product(name: "X-Burger", price: 15.50, stockQuantity: 20)

        #expect(product.name == "X-Burger")
        #expect(product.price == 15.50)
        #expect(product.stockQuantity == 20)
    }

    @Test func persistAndFetchProduct() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Product.self, configurations: config)
        let context = ModelContext(container)

        let product = Product(name: "Coxinha", price: 6.00, stockQuantity: 50)
        context.insert(product)
        try context.save()

        let descriptor = FetchDescriptor<Product>()
        let products = try context.fetch(descriptor)

        #expect(products.count == 1)
        #expect(products.first?.name == "Coxinha")
        #expect(products.first?.price == 6.00)
        #expect(products.first?.stockQuantity == 50)
    }

    @Test func updateProductStock() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Product.self, configurations: config)
        let context = ModelContext(container)

        let product = Product(name: "Refrigerante", price: 5.00, stockQuantity: 30)
        context.insert(product)
        try context.save()

        product.stockQuantity = 25
        try context.save()

        let descriptor = FetchDescriptor<Product>()
        let fetched = try context.fetch(descriptor)
        #expect(fetched.first?.stockQuantity == 25)
    }
}
