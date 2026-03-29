import Foundation
import SwiftData

enum SaleServiceError: Error {
    case insufficientStock
    case invalidQuantity
}

struct SaleService {
    let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    @discardableResult
    func registerSale(product: Product, quantity: Int) throws -> Sale {
        guard quantity > 0 else {
            throw SaleServiceError.invalidQuantity
        }
        guard product.stockQuantity >= quantity else {
            throw SaleServiceError.insufficientStock
        }

        let totalPrice = product.price * Double(quantity)
        let sale = Sale(product: product, quantity: quantity, totalPrice: totalPrice)

        product.stockQuantity -= quantity
        context.insert(sale)
        try context.save()

        return sale
    }

    func salesToday() throws -> [Sale] {
        let startOfDay = Calendar.current.startOfDay(for: .now)
        let descriptor = FetchDescriptor<Sale>()
        let allSales = try context.fetch(descriptor)
        return allSales.filter { $0.date >= startOfDay }
    }

    func totalRevenueToday() throws -> Double {
        let sales = try salesToday()
        return sales.reduce(0) { $0 + $1.totalPrice }
    }

    func lowStockProducts(threshold: Int) throws -> [Product] {
        let descriptor = FetchDescriptor<Product>()
        let allProducts = try context.fetch(descriptor)
        return allProducts.filter { $0.stockQuantity <= threshold }
    }
}
