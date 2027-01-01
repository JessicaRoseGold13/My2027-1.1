import SwiftUI

struct WrapView: View {
    @EnvironmentObject var store: YearStore

    var body: some View {
        Screen(title: "Wrap") {
            Text("Your \(store.year) Wrap")
                .font(.system(size: 30, weight: .heavy, design: .rounded))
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
    }
}

struct WrapCard: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        Card {
            HStack(spacing: 14) {
                Image(systemName: icon).font(.title2).foregroundStyle(Theme.accent).frame(width: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.subheadline).foregroundStyle(Theme.sub)
                    Text(value)
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                }
                Spacer()
            }
        }
    }
}
