import SwiftUI

struct LogView: View {
    @EnvironmentObject var store: YearStore
    @State private var kind = "Book"
    @State private var text = ""
    let kinds = ["Book", "Game", "Plant", "Mood"]

    var body: some View {
        Screen(title: "Log") {
            Card {
                VStack(spacing: 12) {
                    Picker("Kind", selection: $kind) {
                        ForEach(kinds, id: \.self) { Text($0) }
                    }
                    .pickerStyle(.segmented)

                    HStack(spacing: 10) {
                        TextField("What happened?", text: $text)
                            .textFieldStyle(.roundedBorder)
                        Button("Add") {
                            guard !text.isEmpty else { return }
                            store.add(LogEntry(kind: kind, text: text))
                            text = ""
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Theme.accent)
                    }
                }
            }

            if store.entries.isEmpty {
                Card {
                    Text("Nothing logged yet. Add a book, a game, a plant or a mood. 🌱")
                        .font(.footnote).foregroundStyle(Theme.sub)
                }
            } else {
                ForEach(store.entries) { entry in
                    Card {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.kind)
                                .font(.caption).foregroundStyle(Theme.accent)
                            Text(entry.text).foregroundStyle(.white)
                        }
                    }
                }
            }
        }
    }
}
