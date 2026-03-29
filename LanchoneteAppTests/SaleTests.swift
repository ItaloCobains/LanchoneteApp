import Testing
import Foundation
import SwiftData
@testable import LanchoneteApp

@Suite(.serialized)
struct SaleTests {
    @Test func createSaleWithProduct() {
        let product = Product(name: "X-Burger", price: 15.50, stockQuantity: 20)
        let sale = Sale(product: product, quantity: 2, totalPrice: 31.00)

        #expect(sale.product?.name == "X-Burger")
        #expect(sale.quantity == 2)
        #expect(sale.totalPrice == 31.00)
    }

    @Test func persistAndFetchSale() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Product.self, Sale.self, configurations: config)
        let context = ModelContext(container)

        let product = Product(name: "Coxinha", price: 6.00, stockQuantity: 50)
        context.insert(product)

        let sale = Sale(product: product, quantity: 3, totalPrice: 18.00)
        context.insert(sale)
        try context.save()

        let descriptor = FetchDescriptor<Sale>()
        let sales = try context.fetch(descriptor)

        #expect(sales.count == 1)
        #expect(sales.first?.product?.name == "Coxinha")
        #expect(sales.first?.quantity == 3)
        #expect(sales.first?.totalPrice == 18.00)
    }

    @Test func saleDateIsSetAutomatically() {
        let product = Product(name: "Suco", price: 8.00, stockQuantity: 10)
        let before = Date.now
        let sale = Sale(product: product, quantity: 1, totalPrice: 8.00)
        let after = Date.now

        #expect(sale.date >= before)
        #expect(sale.date <= after)
    }
}
