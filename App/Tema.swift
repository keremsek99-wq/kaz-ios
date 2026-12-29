import SwiftUI

extension Color {
    static let kazPembe = Color(red: 1.0, green: 0.612, blue: 0.784)
    static let kazSiyah = Color(red: 0.039, green: 0.039, blue: 0.039)
    static let kazGaga = Color(red: 1.0, green: 0.353, blue: 0.149)
    static let kazAlarm = Color(red: 0.78, green: 0.20, blue: 0.039)
    static let kazNane = Color(red: 0.749, green: 0.91, blue: 0.824)
    static let kazSari = Color(red: 1.0, green: 0.835, blue: 0.42)
    static let kazSis = Color(red: 0.945, green: 0.945, blue: 0.957)
    static let kazYesil = Color(red: 0.055, green: 0.486, blue: 0.353)
    static let kazGri = Color(red: 0.333, green: 0.333, blue: 0.361)
}

extension Font {
    static func kaz(_ boyut: CGFloat, _ stil: Font.TextStyle = .title) -> Font {
        .custom("Gabarito-ExtraBold", size: boyut, relativeTo: stil)
    }
}

struct KazDugmesi: ButtonStyle {
    var koyu = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16).padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 54)
            .foregroundStyle(koyu ? Color.white : Color.kazSiyah)
            .background(koyu ? Color.kazSiyah : Color.kazSis, in: RoundedRectangle(cornerRadius: 27))
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}
