import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var context
    @Query private var products: [Product]
    @Query private var sales: [Sale]

    private var todaySales: [Sale] {
        let startOfDay = Calendar.current.startOfDay(for: .now)
        return sales.filter { $0.date >= startOfDay }
    }

    private var todayRevenue: Double {
        todaySales.reduce(0) { $0 + $1.totalPrice }
    }

    private var lowStockProducts: [Product] {
        products.filter { $0.stockQuantity <= 5 }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Vendas Hoje") {
                    HStack {
                        Label("Total de Vendas", systemImage: "cart.fill")
                        Spacer()
                        Text("\(todaySales.count)")
                            .font(.title2)
                            .bold()
                    }
                    HStack {
                        Label("Faturamento", systemImage: "dollarsign.circle.fill")
                        Spacer()
                        Text("R$ \(todayRevenue, specifier: "%.2f")")
                            .font(.title2)
                            .bold()
                            .foregroundStyle(.green)
                    }
                }

                if !lowStockProducts.isEmpty {
                    Section("Estoque Baixo") {
                        ForEach(lowStockProducts) { product in
                            HStack {
                                Text(product.name)
                                Spacer()
                                Text("\(product.stockQuantity) un.")
                                    .foregroundStyle(.red)
                                    .bold()
                            }
                        }
                    }
                }

                Section("Resumo do Estoque") {
                    HStack {
                        Label("Produtos cadastrados", systemImage: "shippingbox")
                        Spacer()
                        Text("\(products.count)")
                    }
                }
            }
            .navigationTitle("Dashboard")
        }
    }
}
