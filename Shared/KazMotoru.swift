import Foundation
import JavaScriptCore

struct Karar: Codable, Equatable {
    /// gecer, emin, bahis, sahte, reklam
    var karar: String
    var kural: String
    var neden: String
    /// Mesajlar, İşlemler, Promosyonlar, Gereksiz
    var klasor: String
    /// Finans, Siparişler, Hatırlatmalar, Operatör, Kamu ya da boş
    var alt: String
    /// Koruma katmanının tanıdığı tür: kod, banka, kargo, randevu, fatura, operator, kamu ya da boş
    var koruma: String
}

/// Test sayfasında ölçülen kural motorunu (engine.js) olduğu gibi çalıştırır.
/// Bir şey ters giderse nil döner; çağıran taraf mesajı gelen kutusunda bırakır.
final class KazMotoru {
    static let ortak = KazMotoru(bundle: .main)

    private let baglam: JSContext?
    private let islev: JSValue?
    private let kilit = NSLock()

    init(bundle: Bundle) {
        guard let url = bundle.url(forResource: "engine", withExtension: "js"),
              let kod = try? String(contentsOf: url, encoding: .utf8),
              let b = JSContext() else {
            baglam = nil
            islev = nil
            return
        }
        b.evaluateScript(kod)
        baglam = b
        let f = b.objectForKeyedSubscript("kaz")
        islev = (b.exception == nil && f?.isObject == true) ? f : nil
    }

    func karar(gonderen: String?, metin: String, ayarlar: Ayarlar) -> Karar? {
        kilit.lock()
        defer { kilit.unlock() }
        guard let baglam, let islev else { return nil }
        baglam.exception = nil
        // Çok uzun metin motoru oyalamasın; SMS zaten bundan kısadır.
        let kisa = String(metin.prefix(2000))
        guard let sonuc = islev.call(withArguments: [gonderen ?? "", kisa, ayarlar.motorJSON]),
              baglam.exception == nil, sonuc.isString,
              let veri = sonuc.toString()?.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(Karar.self, from: veri)
    }

    /// Kelime kural olamıyorsa nedenini, uygunsa nil döner.
    func kelimeHatasi(_ kelime: String) -> String? {
        guard let sonuc = metinIsle("kelimeHatasi", kelime) else { return "Kural şu an denetlenemedi." }
        return sonuc.isEmpty ? nil : sonuc
    }

    /// Mesajdan kural olabilecek kelimeler.
    func kelimeAdaylari(_ metin: String) -> [String] {
        guard let veri = metinIsle("kelimeAdaylari", String(metin.prefix(2000)))?.data(using: .utf8) else { return [] }
        return (try? JSONDecoder().decode([String].self, from: veri)) ?? []
    }

    private func metinIsle(_ ad: String, _ metin: String) -> String? {
        kilit.lock()
        defer { kilit.unlock() }
        guard let baglam, islev != nil else { return nil }
        baglam.exception = nil
        guard let sonuc = baglam.objectForKeyedSubscript(ad)?.call(withArguments: [metin]),
              baglam.exception == nil, sonuc.isString else { return nil }
        return sonuc.toString()
    }
}
