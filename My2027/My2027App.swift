import SwiftUI

@main
struct My2027App: App {
    @StateObject private var store = YearStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: YearStore
    @AppStorage("onboarded") private var onboarded = false

    var body: some View {
        if onboarded {
            ContentView()
        } else {
            OnboardingView { onboarded = true }
        }
    }
}
