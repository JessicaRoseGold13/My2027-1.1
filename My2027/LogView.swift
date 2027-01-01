import SwiftUI

struct LogView: View {
    @EnvironmentObject var store: YearStore
    @State private var kind = "Book"
    @State private var text = ""
    let kinds = ["Book", "Game", "Plant", "Mood"]

    var body: some View {
        NavigationStack {
            VStack {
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
                }
                .padding(.horizontal)

                List {
                    ForEach(store.entries) { entry in
                        VStack(alignment: .leading) {
                            Text(entry.kind).font(.caption).foregroundStyle(.secondary)
                            Text(entry.text)
                        }
                    }
                    .onDelete(perform: store.delete)
                }
            }
            .navigationTitle("Log")
        }
    }
}
