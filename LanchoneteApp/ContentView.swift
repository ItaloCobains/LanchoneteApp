import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar")
                }

            ProductListView()
                .tabItem {
                    Label("Produtos", systemImage: "list.bullet")
                }

            RegisterSaleView()
                .tabItem {
                    Label("Vender", systemImage: "cart")
                }

            SalesHistoryView()
                .tabItem {
                    Label("Historico", systemImage: "clock")
                }
        }
    }
}
