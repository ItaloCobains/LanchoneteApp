import Foundation
import SwiftData

@Model
final class Product {
    var name: String
    var price: Double
    var stockQuantity: Int

    init(name: String, price: Double, stockQuantity: Int) {
        self.name = name
        self.price = price
        self.stockQuantity = stockQuantity
    }
}
