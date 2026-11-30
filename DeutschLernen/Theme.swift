import SwiftUI

enum Theme {
    private static var light: Bool { UserDefaults.standard.string(forKey: "appScheme") == "light" }
    static var bg: Color { light ? Color(hex: "F4F7F5") : Color(hex: "0E1726") }
    static var card: Color { light ? Color.white : Color(hex: "16233A") }
    static var card2: Color { light ? Color(hex: "E6EEE8") : Color(hex: "1C2C48") }
    static let track = Color.white.opacity(0.16)
    static var text: Color { light ? Color(hex: "142016") : Color(hex: "EAF0FA") }
    static var text2: Color { light ? Color(hex: "5C6B62") : Color(hex: "9AA9BF") }
    static let accent = Color(hex: "1F5FBF")
    static let sign = Color(hex: "FFC400")
    static let orange = Color(hex: "FFC400")
    static let ok = Color(hex: "6FD3A1")
    static let bad = Color(hex: "FF9A90")
    static let ink = Color(hex: "10231A")

    static var gradient: LinearGradient {
        LinearGradient(colors: [accent, Color(hex: "0B4EA2")], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static var background: some View {
        Theme.bg
    }

    static func dni(_ n: Int) -> String {
        n == 1 ? "1 dzień" : "\(n) dni"
    }
}

extension View {
    func appBackground() -> some View {
        background { Theme.background.ignoresSafeArea() }
    }

    func themedCard(radius: CGFloat = 22) -> some View {
        let corner = min(max(radius, 18), 22)
        return background(Theme.card, in: RoundedRectangle(cornerRadius: corner, style: .continuous))
    }

    func primaryButton() -> some View {
        font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(Color(hex: "10231A"))
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Theme.ok, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    func ghostButton() -> some View {
        font(.system(size: 15, weight: .semibold, design: .rounded))
            .foregroundStyle(Theme.text)
            .frame(height: 44)
            .padding(.horizontal, 16)
            .background(Theme.card2, in: Capsule())
    }

    func screenChrome() -> some View {
        toolbarBackground(.hidden, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
    }
}

struct MatteGlassButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold, design: .rounded))
            .foregroundStyle(Theme.text)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Theme.card2, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(configuration.isPressed ? 0.65 : 1)
    }
}

struct ThickBar: View {
    var value: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.card2)
                Capsule()
                    .fill(Theme.ok)
                    .frame(width: max(10, geo.size.width * min(1, max(0, value))))
            }
        }
        .frame(height: 12)
    }
}

struct TutorSay: View {
    var text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            TutorAvatar(size: 48)
            Text(text)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.text)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.card2, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}

enum Haptic {
    static func good() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func bad() { UINotificationFeedbackGenerator().notificationOccurred(.error) }
}

extension Color {
    init(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        var n: UInt64 = 0
        Scanner(string: s).scanHexInt64(&n)
        self.init(
            red: Double((n >> 16) & 0xFF) / 255,
            green: Double((n >> 8) & 0xFF) / 255,
            blue: Double(n & 0xFF) / 255
        )
    }
}
