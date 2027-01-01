import SwiftUI
import Photos
import CoreLocation
import EventKit

struct StatsView: View {
    @EnvironmentObject var store: YearStore

    @State private var status: String = "Tap a button to connect a source."
    @State private var photoCount: Int?
    @State private var eventCount: Int?
    @State private var placeName: String?

    var body: some View {
        Screen(title: "Stats") {
            Card {
                Text(status)
                    .font(.footnote)
                    .foregroundStyle(Theme.sub)
            }

            section(title: "Photos", icon: "photo.on.rectangle",
                    value: photoCount.map { "\($0) photos in \(store.year)" } ?? "Not connected",
                    button: "Connect Photos") { requestPhotos() }

            section(title: "Calendar", icon: "calendar",
                    value: eventCount.map { "\($0) events in \(store.year)" } ?? "Not connected",
                    button: "Connect Calendar") { requestCalendar() }

            section(title: "Location", icon: "mappin.and.ellipse",
                    value: placeName ?? "Not connected",
                    button: "Connect Location") { requestLocation() }

            Card {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Health").font(.subheadline).foregroundStyle(.white)
                    Text("Needs a paid Apple Developer account — free Apple IDs can't use HealthKit.")
                        .font(.footnote).foregroundStyle(Theme.sub)
                }
            }
        }
    }

    func section(title: String, icon: String, value: String, button: String, action: @escaping () -> Void) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Image(systemName: icon).foregroundStyle(Theme.accent)
                    Text(title).font(.headline).foregroundStyle(.white)
                }
                Text(value).font(.subheadline).foregroundStyle(Theme.sub)
                Button(button, action: action)
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)
            }
        }
    }

    // MARK: Photos
    func requestPhotos() {
        let current = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        if current == .denied || current == .restricted {
            status = "Photos is blocked. Turn it on in Settings → Privacy & Security → Photos → My 2027."
            return
        }
        PHPhotoLibrary.requestAuthorization(for: .readWrite) { newStatus in
            DispatchQueue.main.async {
                switch newStatus {
                case .authorized, .limited:
                    status = newStatus == .limited
                        ? "Photos connected (limited). Tap again to pick more photos."
                        : "Photos connected."
                    countPhotos()
                default:
                    status = "Photos was not allowed."
                }
            }
        }
    }

    func countPhotos() {
        let cal = Calendar.current
        let year = cal.component(.year, from: Date())
        guard let start = cal.date(from: DateComponents(year: year, month: 1, day: 1)),
              let end = cal.date(from: DateComponents(year: year + 1, month: 1, day: 1)) else { return }
        let opts = PHFetchOptions()
        opts.predicate = NSPredicate(format: "creationDate >= %@ AND creationDate < %@", start as NSDate, end as NSDate)
        let result = PHAsset.fetchAssets(with: .image, options: opts)
        DispatchQueue.main.async { photoCount = result.count }
    }

    // MARK: Calendar
    func requestCalendar() {
        let store = EKEventStore()
        store.requestFullAccessToEvents { granted, _ in
            DispatchQueue.main.async {
                if granted {
                    status = "Calendar connected."
                    countEvents(store)
                } else {
                    status = "Calendar was not allowed. Check Settings → Privacy & Security → Calendars."
                }
            }
        }
    }

    func countEvents(_ store: EKEventStore) {
        let cal = Calendar.current
        let year = cal.component(.year, from: Date())
        guard let start = cal.date(from: DateComponents(year: year, month: 1, day: 1)),
              let end = cal.date(from: DateComponents(year: year + 1, month: 1, day: 1)) else { return }
        let pred = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        let count = store.events(matching: pred).count
        DispatchQueue.main.async { eventCount = count }
    }

    // MARK: Location
    func requestLocation() {
        LocationHelper.shared.request { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let place):
                    placeName = place
                    status = "Location connected."
                case .failure(let message):
                    status = message
                }
            }
        }
    }
}

final class LocationHelper: NSObject, CLLocationManagerDelegate {
    static let shared = LocationHelper()
    private let manager = CLLocationManager()
    private var completion: ((Result<String, LocationError>) -> Void)?

    enum LocationError: Error { case denied, failed }

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func request(completion: @escaping (Result<String, LocationError>) -> Void) {
        self.completion = completion
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            completion(.failure(.denied))
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            completion?(.failure(.denied))
            completion = nil
        default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        CLGeocoder().reverseGeocodeLocation(loc) { placemarks, _ in
            let name = placemarks?.first?.locality ?? placemarks?.first?.name ?? "Somewhere in the world"
            self.completion?(.success(name))
            self.completion = nil
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        completion?(.failure(.failed))
        completion = nil
    }
}
