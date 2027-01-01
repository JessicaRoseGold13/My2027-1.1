import SwiftUI

struct WrapView: View {
    @EnvironmentObject var store: YearStore

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        Text("Your \(store.year) Wrap")
                            .font(.system(size: 34, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        WrapCard(icon: "book.fill", title: "Books read", value: "\(store.count("Book"))")
                        WrapCard(icon: "gamecontroller.fill", title: "Games played", value: "\(store.count("Game"))")
                        WrapCard(icon: "leaf.fill", title: "Plants grown", value: "\(store.count("Plant"))")
                        WrapCard(icon: "face.smiling.fill", title: "Moods logged", value: "\(store.count("Mood"))")

                        Card {
                            Text("Photos, places and music will land here once they're connected in Stats.")
                                .font(.footnote).foregroundStyle(Theme.sub)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Wrap")
            .toolbarBackground(Theme.bg, for: .navigationBar)
        }
    }
}

struct WrapCard: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        Card {
            HStack(spacing: 16) {
                Image(systemName: icon).font(.title2).foregroundStyle(Theme.accent).frame(width: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.subheadline).foregroundStyle(Theme.sub)
                    Text(value).font(.system(size: 30, weight: .heavy, design: .rounded)).foregroundStyle(.white)
                }
                Spacer()
            }
        }
    }
}
