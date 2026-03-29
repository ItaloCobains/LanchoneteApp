import SwiftUI
import SwiftData

@main
struct LanchoneteAppMain: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Product.self, Sale.self])
    }
}
