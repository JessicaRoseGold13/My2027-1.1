import SwiftUI

final class YearStore: ObservableObject {
    @Published var entries: [LogEntry] = []

    /// The year the app is currently about. Changes by itself on Jan 1.
    var year: Int { Calendar.current.component(.year, from: Date()) }
    var title: String { "My \(year)" }

    /// Days elapsed in the current year.
    var dayOfYear: Int {
        Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
    }

    var daysLeft: Int {
        let range = Calendar.current.range(of: .day, in: .year, for: Date())
        return (range?.count ?? 365) - dayOfYear
    }

    private var fileURL: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("entries.json")
    }

    init() { load() }

    func add(_ entry: LogEntry) {
        entries.insert(entry, at: 0)
        save()
    }

    func delete(at offsets: IndexSet) {
        entries.remove(atOffsets: offsets)
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(entries) {
            try? data.write(to: fileURL)
        }
    }

    private func load() {
        if let data = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder().decode([LogEntry].self, from: data) {
            entries = decoded
        }
    }
}

struct LogEntry: Codable, Identifiable {
    var id = UUID()
    var kind: String      // "Book", "Game", "Plant", "Mood"
    var text: String
    var date = Date()
}
