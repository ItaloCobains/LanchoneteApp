import SwiftUI
import SwiftData

struct SalesHistoryView: View {
    @Query(sort: \Sale.date, order: .reverse) private var sales: [Sale]

    var body: some View {
        NavigationStack {
            List {
                ForEach(sales) { sale in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(sale.product?.name ?? "Produto removido")
                                .font(.headline)
                            Text("\(sale.quantity) un. x R$ \(sale.product?.price ?? 0, specifier: "%.2f")")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text(sale.date, style: .date)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(sale.date, style: .time)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("R$ \(sale.totalPrice, specifier: "%.2f")")
                            .font(.title3)
                            .bold()
                            .foregroundStyle(.green)
                    }
                }
            }
            .overlay {
                if sales.isEmpty {
                    ContentUnavailableView(
                        "Nenhuma Venda",
                        systemImage: "cart",
                        description: Text("Registre vendas na aba Vender.")
                    )
                }
            }
            .navigationTitle("Historico")
        }
    }
}
