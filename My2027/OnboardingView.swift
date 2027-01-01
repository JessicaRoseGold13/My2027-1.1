import SwiftUI

struct OnboardingView: View {
    let done: () -> Void
    @State private var page = 0

    var body: some View {
        ZStack {
            ScreenBackground()
            VStack(spacing: 28) {
                Spacer()
                Image(systemName: page == 0 ? "calendar" : page == 1 ? "chart.bar.fill" : "lock.shield.fill")
                    .font(.system(size: 84, weight: .bold))
                    .foregroundStyle(Theme.accent)
                    .contentTransition(.symbolEffect(.replace))

                Text(title).font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white).multilineTextAlignment(.center)
                Text(subtitle).font(.body).foregroundStyle(Theme.sub)
                    .multilineTextAlignment(.center).padding(.horizontal, 32)

                Spacer()

                HStack(spacing: 8) {
                    ForEach(0..<3) { i in
                        Capsule().fill(i == page ? Theme.accent : Color.white.opacity(0.2))
                            .frame(width: i == page ? 26 : 8, height: 8)
                    }
                }
                .animation(.spring, value: page)

                Button {
                    if page < 2 { withAnimation { page += 1 } } else { done() }
                } label: {
                    Text(page < 2 ? "Next" : "Get started")
                        .font(.headline).foregroundStyle(.black)
                        .frame(maxWidth: .infinity).padding(.vertical, 16)
                        .background(Theme.accent, in: Capsule())
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 24)
            }
        }
    }

    var title: String {
        switch page {
        case 0: return "My 2027"
        case 1: return "Your year, in numbers"
        default: return "Private by design"
        }
    }
    var subtitle: String {
        switch page {
        case 0: return "A year-in-review that lives on your phone and updates itself every January."
        case 1: return "Photos, places, music, events — plus anything you log yourself, like books and plants."
        default: return "Nothing leaves your device. No account, no cloud, no tracking."
        }
    }
}
