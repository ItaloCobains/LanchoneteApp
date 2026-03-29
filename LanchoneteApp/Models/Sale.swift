import Foundation
import SwiftData

@Model
final class Sale {
    var product: Product?
    var quantity: Int
    var totalPrice: Double
    var date: Date

    init(product: Product, quantity: Int, totalPrice: Double, date: Date = .now) {
        self.product = product
        self.quantity = quantity
        self.totalPrice = totalPrice
        self.date = date
    }
}
