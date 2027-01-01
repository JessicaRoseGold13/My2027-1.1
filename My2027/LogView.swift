import SwiftUI

struct LogView: View {
    @EnvironmentObject var store: YearStore
    @State private var kind = "Book"
    @State private var text = ""
    let kinds = ["Book", "Game", "Plant", "Mood"]

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                VStack(spacing: 12) {
                    Picker("Kind", selection: $kind) {
                        ForEach(kinds, id: \.self) { Text($0) }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    HStack {
                        TextField("What happened?", text: $text)
                            .textFieldStyle(.roundedBorder)
                        Button("Add") {
                            guard !text.isEmpty else { return }
                            store.add(LogEntry(kind: kind, text: text))
                            text = ""
                        }
                        .buttonStyle(.borderedProminent).tint(Theme.accent)
                    }
                    .padding(.horizontal)

                    List {
                        ForEach(store.entries) { entry in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(entry.kind).font(.caption).foregroundStyle(Theme.accent)
                                Text(entry.text).foregroundStyle(.white)
                            }
                            .listRowBackground(Theme.card)
                        }
                        .onDelete(perform: store.delete)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Log")
            .toolbarBackground(Theme.bg, for: .navigationBar)
        }
    }
}
