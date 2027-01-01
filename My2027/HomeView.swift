import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: YearStore

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        Card {
                            VStack(alignment: .leading, spacing: 14) {
                                Text(store.title)
                                    .font(.system(size: 40, weight: .heavy, design: .rounded))
                                    .foregroundStyle(.white)
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(Color.white.opacity(0.12))
                                        Capsule().fill(LinearGradient(colors: [Theme.accent, Theme.accent2],
                                                                      startPoint: .leading, endPoint: .trailing))
                                            .frame(width: max(8, geo.size.width * store.progress))
                                    }
                                }
                                .frame(height: 10)
                                Text("Day \(store.dayOfYear) of \(store.dayOfYear + store.daysLeft)")
                                    .font(.footnote).foregroundStyle(Theme.sub)
                            }
                        }

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            BigStat(value: "\(store.dayOfYear)", label: "Day of year", icon: "calendar")
                            BigStat(value: "\(store.daysLeft)", label: "Days left", icon: "hourglass")
                            BigStat(value: "\(store.entries.count)", label: "Logged", icon: "square.and.pencil")
                            BigStat(value: "\(store.count("Book"))", label: "Books", icon: "book.fill")
                        }

                        Card {
                            Text("On 1 January this becomes My \(store.year + 1) on its own. ✨")
                                .font(.footnote).foregroundStyle(Theme.sub)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Home")
            .toolbarBackground(Theme.bg, for: .navigationBar)
        }
    }
}
