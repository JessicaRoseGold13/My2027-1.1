import SwiftUI

final class YearStore: ObservableObject {
    @Published var entries: [LogEntry] = []
    @Published var onboarded: Bool = false

    var year: Int { Calendar.current.component(.year, from: Date()) }
    var title: String { "My \(year)" }

    var dayOfYear: Int {
        Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
    }
    var daysLeft: Int {
        let range = Calendar.current.range(of: .day, in: .year, for: Date())
        return (range?.count ?? 365) - dayOfYear
    }
    var progress: Double {
        let total = Double(Calendar.current.range(of: .day, in: .year, for: Date())?.count ?? 365)
        return Double(dayOfYear) / total
    }

    private var dir: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    private var fileURL: URL { dir.appendingPathComponent("entries.json") }

    init() { load() }

    func add(_ entry: LogEntry) { entries.insert(entry, at: 0); save() }
    func delete(at offsets: IndexSet) { entries.remove(atOffsets: offsets); save() }
    func count(_ kind: String) -> Int { entries.filter { $0.kind == kind }.count }

    private func save() {
        if let data = try? JSONEncoder().encode(entries) { try? data.write(to: fileURL) }
    }
    private func load() {
        if let data = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder().decode([LogEntry].self, from: data) { entries = decoded }
    }
}

struct LogEntry: Codable, Identifiable {
    var id = UUID()
    var kind: String
    var text: String
    var date = Date()
}
