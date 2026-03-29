import SwiftUI
import SwiftData

struct ProductListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Product.name) private var products: [Product]
    @State private var showingAddSheet = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(products) { product in
                    NavigationLink {
                        EditProductView(product: product)
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(product.name)
                                    .font(.headline)
                                Text("R$ \(product.price, specifier: "%.2f")")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(product.stockQuantity) un.")
                                .foregroundStyle(product.stockQuantity <= 5 ? .red : .primary)
                        }
                    }
                }
                .onDelete(perform: deleteProducts)
            }
            .overlay {
                if products.isEmpty {
                    ContentUnavailableView(
                        "Nenhum Produto",
                        systemImage: "shippingbox",
                        description: Text("Adicione produtos para comecar.")
                    )
                }
            }
            .navigationTitle("Produtos")
            .toolbar {
                Button {
                    showingAddSheet = true
                } label: {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddProductView()
            }
        }
    }

    private func deleteProducts(at offsets: IndexSet) {
        for index in offsets {
            context.delete(products[index])
        }
    }
}

struct AddProductView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var price = ""
    @State private var stockQuantity = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Nome do produto", text: $name)
                TextField("Preco (R$)", text: $price)
                    #if os(iOS)
                    .keyboardType(.decimalPad)
                    #endif
                TextField("Quantidade em estoque", text: $stockQuantity)
                    #if os(iOS)
                    .keyboardType(.numberPad)
                    #endif
            }
            .navigationTitle("Novo Produto")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        save()
                    }
                    .disabled(name.isEmpty || price.isEmpty || stockQuantity.isEmpty)
                }
            }
        }
    }

    private func save() {
        guard let priceValue = Double(price.replacingOccurrences(of: ",", with: ".")),
              let stockValue = Int(stockQuantity) else { return }
        let product = Product(name: name, price: priceValue, stockQuantity: stockValue)
        context.insert(product)
        dismiss()
    }
}

struct EditProductView: View {
    @Bindable var product: Product
    @State private var priceText: String = ""

    var body: some View {
        Form {
            TextField("Nome", text: $product.name)
            TextField("Preco (R$)", text: $priceText)
                #if os(iOS)
                .keyboardType(.decimalPad)
                #endif
                .onChange(of: priceText) {
                    if let value = Double(priceText.replacingOccurrences(of: ",", with: ".")) {
                        product.price = value
                    }
                }
            Stepper("Estoque: \(product.stockQuantity)", value: $product.stockQuantity, in: 0...9999)
        }
        .navigationTitle("Editar Produto")
        .onAppear {
            priceText = String(format: "%.2f", product.price)
        }
    }
}
