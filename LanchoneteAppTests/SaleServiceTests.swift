import Testing
import Foundation
import SwiftData
@testable import LanchoneteApp

@Suite(.serialized)
struct SaleServiceTests {
    private func makeContext() throws -> ModelContext {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Product.self, Sale.self, configurations: config)
        return ModelContext(container)
    }

    @Test func registerSaleDeductsStock() throws {
        let context = try makeContext()
        let product = Product(name: "X-Burger", price: 15.50, stockQuantity: 20)
        context.insert(product)
        try context.save()

        let service = SaleService(context: context)
        let sale = try service.registerSale(product: product, quantity: 3)

        #expect(sale.quantity == 3)
        #expect(sale.totalPrice == 46.50)
        #expect(product.stockQuantity == 17)
    }

    @Test func registerSaleCalculatesTotalPrice() throws {
        let context = try makeContext()
        let product = Product(name: "Coxinha", price: 6.00, stockQuantity: 50)
        context.insert(product)
        try context.save()

        let service = SaleService(context: context)
        let sale = try service.registerSale(product: product, quantity: 5)

        #expect(sale.totalPrice == 30.00)
    }

    @Test func registerSaleFailsWhenInsufficientStock() throws {
        let context = try makeContext()
        let product = Product(name: "Suco", price: 8.00, stockQuantity: 2)
        context.insert(product)
        try context.save()

        let service = SaleService(context: context)

        #expect(throws: SaleServiceError.insufficientStock) {
            try service.registerSale(product: product, quantity: 5)
        }
        #expect(product.stockQuantity == 2)
    }

    @Test func registerSaleFailsWithZeroQuantity() throws {
        let context = try makeContext()
        let product = Product(name: "Pastel", price: 7.00, stockQuantity: 10)
        context.insert(product)
        try context.save()

        let service = SaleService(context: context)

        #expect(throws: SaleServiceError.invalidQuantity) {
            try service.registerSale(product: product, quantity: 0)
        }
    }

    @Test func salesTodayReturnsSalesFromToday() throws {
        let context = try makeContext()
        let product = Product(name: "X-Burger", price: 15.50, stockQuantity: 100)
        context.insert(product)

        let service = SaleService(context: context)
        _ = try service.registerSale(product: product, quantity: 2)
        _ = try service.registerSale(product: product, quantity: 1)

        let todaySales = try service.salesToday()
        #expect(todaySales.count == 2)
    }

    @Test func totalRevenueToday() throws {
        let context = try makeContext()
        let product = Product(name: "X-Burger", price: 15.50, stockQuantity: 100)
        context.insert(product)

        let service = SaleService(context: context)
        _ = try service.registerSale(product: product, quantity: 2) // 31.00
        _ = try service.registerSale(product: product, quantity: 3) // 46.50

        let revenue = try service.totalRevenueToday()
        #expect(revenue == 77.50)
    }

    @Test func lowStockProductsReturnsProductsBelowThreshold() throws {
        let context = try makeContext()
        let low = Product(name: "Suco", price: 8.00, stockQuantity: 3)
        let ok = Product(name: "Agua", price: 3.00, stockQuantity: 50)
        let empty = Product(name: "Pastel", price: 7.00, stockQuantity: 0)
        context.insert(low)
        context.insert(ok)
        context.insert(empty)
        try context.save()

        let service = SaleService(context: context)
        let lowStock = try service.lowStockProducts(threshold: 5)

        #expect(lowStock.count == 2)
        let names = lowStock.map(\.name)
        #expect(names.contains("Suco"))
        #expect(names.contains("Pastel"))
    }
}
