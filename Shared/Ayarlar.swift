import Foundation

/// Uygulama yazar, filtre uzantısı yalnızca okur (iOS uzantının yazmasına izin vermez).
struct Ayarlar: Codable, Equatable {
    var gecenler: [String] = []
    /// Doğrulama kodları ana kutuda mı kalsın, İşlemler klasörüne mi gitsin
    var kodlarIslemlerde = false
    var promosyonAyir = true
    var islemAyir = true

    static let anahtar = "ayarlar"

    static var depo: UserDefaults? {
        guard let grup = Bundle.main.object(forInfoDictionaryKey: "KazAppGroup") as? String else { return nil }
        return UserDefaults(suiteName: grup)
    }

    static func oku() -> Ayarlar {
        guard let veri = depo?.data(forKey: anahtar),
              let a = try? JSONDecoder().decode(Ayarlar.self, from: veri) else { return Ayarlar() }
        return a
    }

    func kaydet() {
        guard let veri = try? JSONEncoder().encode(self) else { return }
        Self.depo?.set(veri, forKey: Self.anahtar)
    }

    var motorJSON: String {
        struct M: Encodable { let gecenler: [String]; let kodlar: String; let kapali: [String] }
        var kapali: [String] = []
        if !promosyonAyir { kapali.append("Promosyonlar") }
        if !islemAyir { kapali.append("İşlemler") }
        let m = M(gecenler: gecenler, kodlar: kodlarIslemlerde ? "İşlemler" : "Mesajlar", kapali: kapali)
        guard let veri = try? JSONEncoder().encode(m) else { return "" }
        return String(decoding: veri, as: UTF8.self)
    }
}
