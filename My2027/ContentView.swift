import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }
            StatsView()
                .tabItem { Label("Stats", systemImage: "chart.bar.fill") }
            WrapView()
                .tabItem { Label("Wrap", systemImage: "sparkles") }
            LogView()
                .tabItem { Label("Log", systemImage: "square.and.pencil") }
        }
    }
}
