import SwiftUI
import SwiftData

struct RegisterSaleView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Product.name) private var products: [Product]
    @State private var selectedProduct: Product?
    @State private var quantity = 1
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var showSuccess = false

    private var total: Double {
        guard let product = selectedProduct else { return 0 }
        return product.price * Double(quantity)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Produto") {
                    Picker("Selecione", selection: $selectedProduct) {
                        Text("Nenhum").tag(nil as Product?)
                        ForEach(products) { product in
                            Text("\(product.name) (R$ \(product.price, specifier: "%.2f"))")
                                .tag(product as Product?)
                        }
                    }

                    if let product = selectedProduct {
                        HStack {
                            Text("Estoque disponivel")
                            Spacer()
                            Text("\(product.stockQuantity) un.")
                                .foregroundStyle(product.stockQuantity <= 5 ? .red : .secondary)
                        }
                    }
                }

                Section("Quantidade") {
                    Stepper("\(quantity) un.", value: $quantity, in: 1...999)
                }

                Section("Total") {
                    Text("R$ \(total, specifier: "%.2f")")
                        .font(.title)
                        .bold()
                        .foregroundStyle(.green)
                }

                Section {
                    Button {
                        registerSale()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Registrar Venda")
                                .bold()
                            Spacer()
                        }
                    }
                    .disabled(selectedProduct == nil)
                }
            }
            .navigationTitle("Nova Venda")
            .alert("Erro", isPresented: $showAlert) {
                Button("OK") {}
            } message: {
                Text(alertMessage)
            }
            .alert("Venda Registrada", isPresented: $showSuccess) {
                Button("OK") {
                    selectedProduct = nil
                    quantity = 1
                }
            } message: {
                Text("Venda registrada com sucesso!")
            }
        }
    }

    private func registerSale() {
        guard let product = selectedProduct else { return }
        let service = SaleService(context: context)
        do {
            try service.registerSale(product: product, quantity: quantity)
            showSuccess = true
        } catch SaleServiceError.insufficientStock {
            alertMessage = "Estoque insuficiente. Disponivel: \(product.stockQuantity) un."
            showAlert = true
        } catch SaleServiceError.invalidQuantity {
            alertMessage = "Quantidade invalida."
            showAlert = true
        } catch {
            alertMessage = "Erro inesperado: \(error.localizedDescription)"
            showAlert = true
        }
    }
}
