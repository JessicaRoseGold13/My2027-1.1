import SwiftUI
import Photos
import CoreLocation
import EventKit

struct StatsView: View {
    @StateObject private var loc = LocationHelper()
    @State private var photoCount: Int?
    @State private var eventCount: Int?
    @State private var status: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        Card {
                            HStack {
                                Image(systemName: "info.circle").foregroundStyle(Theme.accent)
                                Text(status.isEmpty ? "Tap a button to connect a source." : status)
                                    .font(.footnote).foregroundStyle(Theme.sub)
                            }
                        }
                        BigStat(value: photoCount.map(String.init) ?? "—", label: "Photos this year", icon: "photo.on.rectangle.angled")
                        Button("Allow Photos") { requestPhotos() }.buttonStyle(.borderedProminent).tint(Theme.accent)

                        BigStat(value: eventCount.map(String.init) ?? "—", label: "Events this year", icon: "calendar")
                        Button("Allow Calendar") { requestCalendar() }.buttonStyle(.borderedProminent).tint(Theme.accent)

                        BigStat(value: loc.placeName ?? "—", label: "Current place", icon: "mappin.and.ellipse")
                        Button("Allow Location") { loc.request() }.buttonStyle(.borderedProminent).tint(Theme.accent)

                        Card {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Health").font(.headline).foregroundStyle(.white)
                                Text("Health data needs a paid Apple Developer account, so it's off for now.")
                                    .font(.footnote).foregroundStyle(Theme.sub)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Stats")
            .toolbarBackground(Theme.bg, for: .navigationBar)
        }
    }

    func requestPhotos() {
        PHPhotoLibrary.requestAuthorization(for: .readWrite) { st in
            DispatchQueue.main.async {
                switch st {
                case .authorized, .limited:
                    status = st == .limited ? "Limited access — tap Allow Photos again to add more." : "Photos connected."
                    countPhotos()
                case .denied, .restricted:
                    status = "Photos is off. Turn it on in Settings → Privacy → Photos."
                default:
                    status = "Photos not decided yet."
                }
            }
        }
    }

    func countPhotos() {
        let cal = Calendar.current
        let year = cal.component(.year, from: Date())
        let start = cal.date(from: DateComponents(year: year, month: 1, day: 1))!
        let end = cal.date(from: DateComponents(year: year + 1, month: 1, day: 1))!
        let opts = PHFetchOptions()
        opts.predicate = NSPredicate(format: "creationDate >= %@ AND creationDate < %@", start as NSDate, end as NSDate)
        let result = PHAsset.fetchAssets(with: .image, options: opts)
        DispatchQueue.main.async { photoCount = result.count }
    }

    func requestCalendar() {
        let store = EKEventStore()
        store.requestFullAccessToEvents { granted, _ in
            DispatchQueue.main.async {
                guard granted else {
                    status = "Calendar is off. Turn it on in Settings → Privacy → Calendars."
                    return
                }
                status = "Calendar connected."
                let cal = Calendar.current
                let year = cal.component(.year, from: Date())
                let start = cal.date(from: DateComponents(year: year, month: 1, day: 1))!
                let end = cal.date(from: DateComponents(year: year + 1, month: 1, day: 1))!
                let pred = store.predicateForEvents(withStart: start, end: end, calendars: nil)
                eventCount = store.events(matching: pred).count
            }
        }
    }
}

final class LocationHelper: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var placeName: String?

    override init() {
        super.init()
        manager.delegate = self
    }

    func request() {
        manager.requestWhenInUseAuthorization()
        manager.requestLocation()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.first else { return }
        CLGeocoder().reverseGeocodeLocation(loc) { places, _ in
            DispatchQueue.main.async {
                self.placeName = places?.first?.locality ?? places?.first?.name ?? "Somewhere"
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        DispatchQueue.main.async { self.placeName = "Location off" }
    }
}
