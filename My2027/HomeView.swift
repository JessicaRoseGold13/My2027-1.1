import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: YearStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Text(store.title)
                        .font(.largeTitle.bold())

                    HStack(spacing: 12) {
                        StatCard(value: "\(store.dayOfYear)", label: "Day of year")
                        StatCard(value: "\(store.daysLeft)", label: "Days left")
                    }
                    HStack(spacing: 12) {
                        StatCard(value: "\(store.entries.count)", label: "Logged")
                        StatCard(value: "\(store.entries.filter { $0.kind == "Book" }.count)", label: "Books")
                    }

                    Text("Your year updates itself — on 1 Jan it becomes My \(store.year + 1) ✨")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 8)
                }
                .padding()
            }
            .navigationTitle("Home")
        }
    }
}

struct StatCard: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.system(size: 34, weight: .bold, design: .rounded))
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 18))
    }
}
