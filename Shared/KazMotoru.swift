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
}
