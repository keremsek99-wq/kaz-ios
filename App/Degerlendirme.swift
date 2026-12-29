import Foundation

/// App Store değerlendirme penceresinin ne zaman istenebileceği.
/// Kurulum bitmiş, uygulama en az 3 kez açılmış, "Kaza sor" en az 3 kez net sonuç vermiş olmalı.
/// Her sürümde en fazla bir kez istenir; ilk açılışta, kurulumda ve hatadan sonra istenmez.
struct Degerlendirme: Equatable {
    static let enAzAcilis = 3
    static let enAzNetSonuc = 3

    var kurulumBitti = false
    var acilis = 0
    var netSonuc = 0
    var sorulanSurum = ""

    func istenebilir(surum: String, sonKarar: Karar?) -> Bool {
        guard let sonKarar, Self.net(sonKarar) else { return false }
        return kurulumBitti && acilis >= Self.enAzAcilis && netSonuc >= Self.enAzNetSonuc && sorulanSurum != surum
    }

    static func net(_ k: Karar) -> Bool { k.karar != "emin" }
}
