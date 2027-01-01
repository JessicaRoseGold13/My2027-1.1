import SwiftUI
import Photos
import EventKit
import HealthKit

struct StatsView: View {
    @State private var photoCount: Int?
    @State private var eventCount: Int?
    @State private var steps: Int?

    var body: some View {
        NavigationStack {
            List {
                Section("Photos") {
                    row("Photos this year", photoCount.map(String.init) ?? "—")
                    Button("Allow Photos") { requestPhotos() }
                }
                Section("Calendar") {
                    row("Events this year", eventCount.map(String.init) ?? "—")
                    Button("Allow Calendar") { requestCalendar() }
                }
                Section("Health") {
                    row("Steps this year", steps.map { "\($0)" } ?? "—")
                    Button("Allow Health") { requestHealth() }
                }
                Section("Coming soon") {
                    Text("Places (Location) and Music listening need a bit more setup — we'll add them next.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Stats")
        }
    }

    func row(_ label: String, _ value: String) -> some View {
        HStack { Text(label); Spacer(); Text(value).bold() }
    }

    func yearStart() -> Date {
        let year = Calendar.current.component(.year, from: Date())
        return Calendar.current.date(from: DateComponents(year: year, month: 1, day: 1))!
    }

    func yearEnd() -> Date {
        let year = Calendar.current.component(.year, from: Date())
        return Calendar.current.date(from: DateComponents(year: year + 1, month: 1, day: 1))!
    }

    // MARK: Photos
    func requestPhotos() {
        PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
            guard status == .authorized || status == .limited else { return }
            let opts = PHFetchOptions()
            opts.predicate = NSPredicate(format: "creationDate >= %@ AND creationDate < %@",
                                         yearStart() as NSDate, yearEnd() as NSDate)
            let result = PHAsset.fetchAssets(with: .image, options: opts)
            DispatchQueue.main.async { photoCount = result.count }
        }
    }

    // MARK: Calendar
    func requestCalendar() {
        let store = EKEventStore()
        store.requestFullAccessToEvents { granted, _ in
            guard granted else { return }
            let pred = store.predicateForEvents(withStart: yearStart(), end: yearEnd(), calendars: nil)
            let count = store.events(matching: pred).count
            DispatchQueue.main.async { eventCount = count }
        }
    }

    // MARK: Health
    func requestHealth() {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        let store = HKHealthStore()
        let stepType = HKQuantityType(.stepCount)
        store.requestAuthorization(toShare: [], read: [stepType]) { granted, _ in
            guard granted else { return }
            let pred = HKQuery.predicateForSamples(withStart: yearStart(), end: Date())
            let q = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: pred, options: .cumulativeSum) { _, stats, _ in
                let total = stats?.sumQuantity()?.doubleValue(for: .count()) ?? 0
                DispatchQueue.main.async { steps = Int(total) }
            }
            store.execute(q)
        }
    }
}
