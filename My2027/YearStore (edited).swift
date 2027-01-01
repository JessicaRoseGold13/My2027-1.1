import SwiftUI

final class YearStore: ObservableObject {
    @Published var entries: [LogEntry] = []

    var year: Int { Calendar.current.component(.year, from: Date()) }
    var title: String { "My \(year)" }

    var dayOfYear: Int {
        Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
    }

    var daysInYear: Int {
        Calendar.current.range(of: .day, in: .year, for: Date())?.count ?? 365
    }

    var daysLeft: Int { daysInYear - dayOfYear }

    var progress: Double {
        Double(dayOfYear) / Double(max(daysInYear, 1))
    }

    func count(_ kind: String) -> Int {
        entries.filter { $0.kind == kind }.count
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
    var kind: String
    var text: String
    var date = Date()
}
