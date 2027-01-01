import SwiftUI

enum Theme {
    static let bg = Color(red: 0.07, green: 0.09, blue: 0.16)
    static let card = Color(red: 0.13, green: 0.16, blue: 0.26)
    static let accent = Color(red: 0.47, green: 0.67, blue: 1.0)
    static let accent2 = Color(red: 0.72, green: 0.55, blue: 1.0)
    static let text = Color.white
    static let sub = Color.white.opacity(0.6)
}

struct Card<Content: View>: View {
    let content: Content
    init(@ViewBuilder _ content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct BigStat: View {
    let value: String
    let label: String
    let icon: String
    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon).font(.title3).foregroundStyle(Theme.accent)
                Text(value).font(.system(size: 32, weight: .heavy, design: .rounded)).foregroundStyle(Theme.text)
                Text(label).font(.caption).foregroundStyle(Theme.sub)
            }
        }
    }
}

struct ScreenBackground: View {
    var body: some View {
        LinearGradient(colors: [Theme.bg, Color(red: 0.10, green: 0.07, blue: 0.20)],
                       startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}
