import SwiftUI

enum Theme {
    static let bg = Color(red: 0.07, green: 0.09, blue: 0.16)
    static let card = Color(red: 0.13, green: 0.16, blue: 0.26)
    static let accent = Color(red: 0.47, green: 0.67, blue: 1.0)
    static let accent2 = Color(red: 0.72, green: 0.55, blue: 1.0)
    static let text = Color.white
    static let sub = Color.white.opacity(0.6)
}

/// Full-screen background that never pushes content off the edges.
struct ScreenBackground: View {
    var body: some View {
        LinearGradient(colors: [Theme.bg, Color(red: 0.10, green: 0.07, blue: 0.20)],
                       startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}

/// A scrollable screen with the background behind it and safe padding on all sides.
struct Screen<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        content()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.bg, for: .navigationBar)
        }
    }
}

struct Card<Content: View>: View {
    let content: Content
    init(@ViewBuilder _ content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

struct BigStat: View {
    let value: String
    let label: String
    let icon: String
    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 6) {
                Image(systemName: icon).font(.title3).foregroundStyle(Theme.accent)
                Text(value)
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .foregroundStyle(Theme.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(label).font(.caption).foregroundStyle(Theme.sub)
            }
        }
    }
}
