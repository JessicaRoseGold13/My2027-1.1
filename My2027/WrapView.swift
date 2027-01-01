import SwiftUI

struct WrapView: View {
    @EnvironmentObject var store: YearStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Your \(store.year) Wrap")
                        .font(.title.bold())

                    WrapCard(icon: "book.fill", title: "Books read", value: "\(store.entries.filter { $0.kind == "Book" }.count)")
                    WrapCard(icon: "gamecontroller.fill", title: "Games played", value: "\(store.entries.filter { $0.kind == "Game" }.count)")
                    WrapCard(icon: "leaf.fill", title: "Plants grown", value: "\(store.entries.filter { $0.kind == "Plant" }.count)")
                    WrapCard(icon: "face.smiling.fill", title: "Moods logged", value: "\(store.entries.filter { $0.kind == "Mood" }.count)")

                    Text("More stats (photos, places, music) will show up here once they're wired in.")
                        .font(.footnote).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            }
            .navigationTitle("Wrap")
        }
    }
}

struct WrapCard: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon).font(.title2).frame(width: 40)
            VStack(alignment: .leading) {
                Text(title).font(.headline)
                Text(value).font(.title.bold())
            }
            Spacer()
        }
        .padding()
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 18))
    }
}
